create function loxada_link.prepare_ping() returns jsonb
language plpgsql security invoker set search_path=pg_catalog as $$
declare j loxada_link.job%rowtype;k loxada_link.peer_key%rowtype; v_secret bytea; n uuid:=gen_random_uuid(); aid uuid; created bigint:=floor(extract(epoch from clock_timestamp())); raw text;
begin
 update loxada_link.job set state='review',last_status='retry_limit',lease_until=null where operation='ping' and state in ('pending','inflight') and attempts>=8 and (lease_until is null or lease_until<=clock_timestamp());
 select * into j from loxada_link.job where operation='ping' and state in ('pending','inflight') and next_at<=clock_timestamp() and (lease_until is null or lease_until<=clock_timestamp()) and attempts<8 order by next_at,id for update skip locked limit 1;
 if not found then return null; end if;
 select * into k from loxada_link.peer_key where direction='send' and peer=j.peer and enabled and valid_from<=clock_timestamp() and valid_until>clock_timestamp()+interval '90 seconds' and j.operation=any(capabilities) order by valid_from desc,key_id limit 1 for share;
 if not found then update loxada_link.job set state='review',last_status='key_unavailable',lease_until=null where id=j.id;return null;end if;
 v_secret:=loxada_link.secret(k.secret_id);
 if v_secret is null then raise exception 'secret unavailable'; end if;
 raw:=jsonb_build_object('v',1,'environment','classroom','sender',loxada_link.identity(),'audience',j.peer,'key_id',k.key_id,'operation',j.operation,'nonce',n,'created',created,'expires',created+90,'payload',j.payload)::text;
 insert into loxada_link.attempt(job_id,key_id,nonce,request_hash,expires_at) values(j.id,k.key_id,n,sha256(convert_to(raw,'UTF8')),to_timestamp(created+90)) returning id into aid;
 update loxada_link.job set state='inflight',attempts=attempts+1,lease_until=clock_timestamp()+interval '100 seconds',next_at=clock_timestamp()+interval '100 seconds' where id=j.id;
 return jsonb_build_object('attempt_id',aid,'peer',j.peer,'raw',raw,'mac',loxada_link.mac(v_secret,'request',raw));
end $$;

create or replace function loxada_link.operator_prepare() returns jsonb language plpgsql security definer set search_path=pg_catalog as $$
declare actor uuid:=loxada_link.require_operator(); role_name text;
begin
 select role into strict role_name from loxada_hq.account where id=actor;
 if role_name='technical_administrator' then return loxada_link.prepare_ping();end if;
 return loxada_link.prepare_one();
end $$;
create or replace function loxada_link.operator_finish(p_attempt uuid,p_raw text,p_mac text) returns text language plpgsql security definer set search_path=pg_catalog as $$
declare actor uuid:=loxada_link.require_operator();role_name text;
begin
 select role into strict role_name from loxada_hq.account where id=actor;
 if role_name='technical_administrator' and not exists(select 1 from loxada_link.attempt a join loxada_link.job j on j.id=a.job_id where a.id=p_attempt and j.operation='ping') then raise exception 'not authorized' using errcode='42501';end if;
 return loxada_link.finish_one(p_attempt,p_raw,p_mac);
end $$;
revoke all on function loxada_link.prepare_ping() from public,anon,authenticated,service_role;
