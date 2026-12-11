-- I05 complete-period source snapshot. Revisions are immutable membership, not a distributed current watermark.
create table loxada_dw.period_revision(source_id bigint not null references loxada_dw.source_registry(source_id),id uuid not null,period_start date not null,period_end date not null,captured_at timestamptz not null,event_count integer not null check(event_count between 0 and 10000),fingerprint text not null,manifest jsonb not null,reconciled_at timestamptz,primary key(source_id,id),check(period_end>period_start));
create table loxada_dw.period_revision_member(source_id bigint not null,revision_id uuid not null,inbox_id bigint not null references loxada_dw.inbox(id),primary key(source_id,revision_id,inbox_id),foreign key(source_id,revision_id) references loxada_dw.period_revision(source_id,id));
alter table loxada_dw.period_revision enable row level security;
alter table loxada_dw.period_revision_member enable row level security;
revoke all on loxada_dw.period_revision,loxada_dw.period_revision_member from public,anon,authenticated,service_role;
create function loxada_link.receive_period_revision(p_peer text,p jsonb) returns jsonb language plpgsql set search_path=pg_catalog as $$
declare sid bigint;k uuid;st date;en date;cap timestamptz;n integer;fp text;actual_count integer;actual_fp text;pending integer;r loxada_dw.period_revision;
begin
 if p_peer<>'merch-v3-classroom' or jsonb_typeof(p) is distinct from 'object' or (select count(*) from jsonb_object_keys(p))<>6 or not(p ?& array['revision_id','start','end_exclusive','captured_at','event_count','fingerprint']) then raise exception 'invalid period manifest';end if;
 k:=(p->>'revision_id')::uuid;st:=(p->>'start')::date;en:=(p->>'end_exclusive')::date;cap:=(p->>'captured_at')::timestamptz;n:=(p->>'event_count')::integer;fp:=p->>'fingerprint';
 if k is null or st is null or en is null or en<=st or en-st>1097 or en>(cap at time zone 'Asia/Manila')::date or cap>clock_timestamp()+interval '15 seconds' or n not between 0 and 10000 or coalesce(fp,'') !~ '^[a-f0-9]{64}$' then raise exception 'invalid snapshot bounds';end if;
 select source_id into strict sid from loxada_dw.source_registry where namespace=p_peer and enabled and environment='classroom';
 insert into loxada_dw.period_revision(source_id,id,period_start,period_end,captured_at,event_count,fingerprint,manifest) values(sid,k,st,en,cap,n,fp,p) on conflict do nothing;
 select * into strict r from loxada_dw.period_revision where source_id=sid and id=k for update;
 if r.manifest is distinct from p then raise exception 'revision conflict';end if;
 if r.reconciled_at is not null then return jsonb_build_object('status','accepted','revision_id',k,'fingerprint',fp,'event_count',n);end if;
 -- Materialize membership and digest together from one SQL snapshot. No concurrent fact may enter a sealed report.
 with candidates as materialized(
 select id,event_id,event_type,envelope,applied_at from loxada_dw.inbox where source_id=sid and ((envelope->>'occurred_at')::timestamptz at time zone 'Asia/Manila')::date>=st and ((envelope->>'occurred_at')::timestamptz at time zone 'Asia/Manila')::date<en and (envelope->>'recorded_at')::timestamptz<=cap limit 10001
 ), stats as (
 select count(*)::integer cnt,count(*) filter(where applied_at is null)::integer waiting,encode(sha256(convert_to(coalesce(string_agg(event_id||':'||event_type||':'||encode(sha256(convert_to((envelope->'payload')::text,'UTF8')),'hex')||':'||(envelope->>'occurred_at')||':'||(envelope->>'recorded_at'),E'\n' order by event_id),''),'UTF8')),'hex') digest from candidates
 ), inserted as (
 insert into loxada_dw.period_revision_member(source_id,revision_id,inbox_id) select sid,k,c.id from candidates c cross join stats s where s.cnt=n and s.waiting=0 and s.digest=fp on conflict do nothing returning inbox_id
 )
 select cnt,waiting,digest into actual_count,pending,actual_fp from stats;
 if actual_count<>n or actual_fp<>fp or pending>0 then return jsonb_build_object('status','staged','revision_id',k,'fingerprint',fp,'event_count',n,'observed',actual_count,'pending',pending);end if;
 if (select count(*) from loxada_dw.period_revision_member where source_id=sid and revision_id=k)<>n then raise exception 'revision membership mismatch';end if;
 update loxada_dw.period_revision set reconciled_at=clock_timestamp() where source_id=sid and id=k;
 return jsonb_build_object('status','accepted','revision_id',k,'fingerprint',fp,'event_count',n);
end$$;
revoke all on function loxada_link.receive_period_revision(text,jsonb) from public,anon,authenticated,service_role;
update loxada_link.peer_key set capabilities=array_append(capabilities,'warehouse.period') where peer='merch-v3-classroom' and direction='receive' and enabled and not('warehouse.period'=any(capabilities));
CREATE OR REPLACE FUNCTION loxada_link.dispatch(p_peer text, p_operation text, p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
begin
 if p_operation='ping' and p_payload='{}'::jsonb then return jsonb_build_object('status','accepted','peer',loxada_link.identity());end if;
 if p_peer='merch-v3-classroom' then
 case p_operation
 when 'warehouse.event' then return loxada_link.receive_event(p_peer,p_payload);
 when 'authority.intent' then return loxada_link.receive_intent(p_peer,p_payload);
 when 'authority.terminal' then return loxada_link.receive_terminal(p_peer,p_payload);
 when 'analytics.query' then return loxada_link.receive_merch_analytics(p_peer,p_payload);
 when 'warehouse.manifest' then return loxada_link.receive_merch_manifest(p_peer,p_payload);
 when 'refund.request' then return loxada_link.receive_refund_request(p_peer,p_payload);
 when 'refund.terminal' then return loxada_link.receive_refund_terminal(p_peer,p_payload);
 when 'warehouse.period' then return loxada_link.receive_period_revision(p_peer,p_payload);
 else null;end case;
 end if;raise exception 'operation unavailable' using errcode='22023';
end$function$;;
