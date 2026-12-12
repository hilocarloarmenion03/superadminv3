-- Enable the already-implemented Anime authority exchange and make the HQ worker peer-aware.
-- The Manga peer remains ping-only until its source contract and receiver handlers are implemented.
alter table loxada_link.worker_peer_config drop constraint if exists worker_peer_config_peer_check;
alter table loxada_link.worker_peer_config add constraint worker_peer_config_peer_check
 check (peer in ('manga-v3-classroom','anime-v3-classroom','merch-v3-classroom'));

do $$
declare n_send integer; n_receive integer;
begin
 select count(*) into n_send from loxada_link.peer_key
 where peer='anime-v3-classroom' and direction='send' and enabled
   and valid_from<=clock_timestamp() and valid_until>clock_timestamp();
 select count(*) into n_receive from loxada_link.peer_key
 where peer='anime-v3-classroom' and direction='receive' and enabled
   and valid_from<=clock_timestamp() and valid_until>clock_timestamp();
 if n_send<>1 or n_receive<>1 then
   raise exception 'Anime signed peer keys must be active in both directions before authority activation';
 end if;
end $$;

update loxada_link.peer_key
set capabilities=array(select distinct x from unnest(capabilities || array['anime.authority.grant','anime.authority.no_grant']::text[]) x order by x)
where peer='anime-v3-classroom' and direction='send' and enabled;
update loxada_link.peer_key
set capabilities=array(select distinct x from unnest(capabilities || array['anime.authority.intent','anime.authority.terminal','anime.authority.cancel']::text[]) x order by x)
where peer='anime-v3-classroom' and direction='receive' and enabled;

-- Report exact peer capabilities without exposing key material.
create or replace function loxada_link.operator_status() returns jsonb
language plpgsql security definer set search_path=pg_catalog as $$
begin
 perform loxada_link.require_operator();
 return jsonb_build_object(
  'peers',coalesce((
   select jsonb_agg(jsonb_build_object(
    'peer',p.peer,
    'send_capabilities',coalesce((select to_jsonb(k.capabilities) from loxada_link.peer_key k
      where k.peer=p.peer and k.direction='send' and k.enabled
        and k.valid_from<=clock_timestamp() and k.valid_until>clock_timestamp()
      order by k.valid_from desc,k.key_id limit 1),'[]'::jsonb),
    'receive_capabilities',coalesce((select to_jsonb(k.capabilities) from loxada_link.peer_key k
      where k.peer=p.peer and k.direction='receive' and k.enabled
        and k.valid_from<=clock_timestamp() and k.valid_until>clock_timestamp()
      order by k.valid_from desc,k.key_id limit 1),'[]'::jsonb),
    'worker_enabled',coalesce(w.enabled,false),
    'last_ping_state',(select j.state from loxada_link.job j where j.peer=p.peer and j.operation='ping' order by j.created_at desc,j.id desc limit 1),
    'last_ping_status',(select j.last_status from loxada_link.job j where j.peer=p.peer and j.operation='ping' order by j.created_at desc,j.id desc limit 1)
   ) order by p.peer)
   from (select distinct peer from loxada_link.peer_key where direction='send' and enabled
      and valid_from<=clock_timestamp() and valid_until>clock_timestamp()) p
   left join loxada_link.worker_peer_config w on w.peer=p.peer
  ),'[]'::jsonb),
  'jobs',coalesce((select jsonb_agg(to_jsonb(t) order by created_at desc) from
   (select id,peer,operation,state,attempts,last_status,created_at,next_at
    from loxada_link.job order by created_at desc limit 50)t),'[]'::jsonb)
 );
end $$;

-- A single scheduled worker handles only explicitly configured peers and fixed HTTPS destinations.
-- It uses the same durable attempt/receipt protocol as the original Merchandise worker.
create or replace procedure loxada_link.run_peer_worker()
language plpgsql
as $$
declare
 v_peers text[];
 v_keys text[];
 target text;
 k text;
 url text;
 p jsonb;
 r loxaDa_http_private.http_response;
 receipt jsonb;
 result_state text;
 err text;
 aid uuid;
 i integer;
 idx integer;
begin
 perform pg_catalog.set_config('search_path','pg_catalog',false);
 if not exists(select 1 from loxada_link.local_identity where singleton and environment='classroom')
    or loxada_link.identity()<>'hq-v3-classroom' then
   raise exception 'wrong source environment';
 end if;
 if pg_catalog.has_schema_privilege('anon','loxada_http_private','USAGE')
    or pg_catalog.has_schema_privilege('authenticated','loxada_http_private','USAGE')
    or pg_catalog.has_schema_privilege('service_role','loxada_http_private','USAGE') then
   raise exception 'network schema not private';
 end if;
 select array_agg(peer order by peer),array_agg(publishable_key order by peer)
 into v_peers,v_keys
 from loxada_link.worker_peer_config where enabled;
 if v_peers is null then return; end if;
 for idx in 1..array_length(v_peers,1) loop
  target:=v_peers[idx]; k:=v_keys[idx];
  url:=case target
   when 'manga-v3-classroom' then 'https://uiwwpxxeperqjmcqcnme.supabase.co/rest/v1/rpc/loxada_exchange_v1'
   when 'anime-v3-classroom' then 'https://apbffzvkvwgsttykjeea.supabase.co/rest/v1/rpc/loxada_exchange_v1'
   when 'merch-v3-classroom' then 'https://qmweyqzscopogtfkuxql.supabase.co/rest/v1/rpc/loxada_exchange_v1'
   else null end;
  if url is null or k is null or k !~ '^sb_publishable_[A-Za-z0-9_-]+$' then
   raise exception 'peer worker configuration invalid';
  end if;
  perform loxada_http_private.http_reset_curlopt();
  if not loxada_http_private.http_set_curlopt('CURLOPT_TIMEOUT_MS','6000')
     or not loxada_http_private.http_set_curlopt('CURLOPT_CONNECTTIMEOUT_MS','3000')
     or not loxada_http_private.http_set_curlopt('CURLOPT_SSL_VERIFYPEER','1')
     or not loxada_http_private.http_set_curlopt('CURLOPT_SSL_VERIFYHOST','2') then
   raise exception 'HTTP transport settings unavailable';
  end if;
  for i in 1..3 loop
   p:=loxada_link.prepare_peer(target);
   if p is null then exit; end if;
   aid:=(p->>'attempt_id')::uuid;
   insert into loxada_link.worker_attempt(attempt_id) values(aid);
   commit; -- Never hold database locks during the remote HTTPS call.
   result_state:='transport_error';err:=null;
   begin
    if p->>'peer' is distinct from target or pg_catalog.octet_length(p->>'raw')>65536
       or coalesce(p->>'mac','') !~ '^[a-f0-9]{64}$' then
      raise exception 'invalid prepared packet';
    end if;
    select * into r from loxada_http_private.http(row(
      'POST',url,
      array[loxada_http_private.http_header('apikey',k),loxada_http_private.http_header('Accept','application/json')],
      'application/json',
      pg_catalog.jsonb_build_object('p_raw',p->>'raw','p_mac',p->>'mac')::text
    )::loxada_http_private.http_request);
    if r.status<>200 or r.content is null or pg_catalog.octet_length(r.content)>150000 then
      raise exception 'invalid transport response';
    end if;
    receipt:=r.content::jsonb;
    if jsonb_typeof(receipt) is distinct from 'object'
       or pg_catalog.octet_length(receipt->>'raw')>65536
       or coalesce(receipt->>'mac','') !~ '^[a-f0-9]{64}$' then
      raise exception 'invalid receipt';
    end if;
    result_state:=loxada_link.finish_one(aid,receipt->>'raw',receipt->>'mac');
   exception when others then
    get stacked diagnostics err=returned_sqlstate;
    result_state:='transport_error';
   end;
   update loxada_link.worker_attempt
   set finished_at=clock_timestamp(),outcome=result_state,error_state=err
   where attempt_id=aid;
   commit;
  end loop;
 end loop;
 delete from loxada_link.worker_attempt
 where attempt_id in (
  select attempt_id from loxada_link.worker_attempt
  where started_at<clock_timestamp()-interval '14 days'
  order by started_at limit 500
 );
end $$;

revoke all on function loxada_link.operator_status() from public,anon,authenticated,service_role;
grant execute on function loxada_link.operator_status() to authenticated;
revoke all on procedure loxada_link.run_peer_worker() from public,anon,authenticated,service_role;
