begin;
do $$
declare q jsonb;payload jsonb;result jsonb;issued bigint:=floor(extract(epoch from clock_timestamp()));denied boolean:=false;
begin
 q:=jsonb_build_object('measure','fulfilled_minor','row','month','column','none','start',current_date-30,'end',current_date,'rank','none','n',10);
 payload:=jsonb_build_object('request_id',gen_random_uuid(),'actor_id',gen_random_uuid(),'role','administrator','department','merchandise','grant_revision',clock_timestamp(),'issued',issued,'expires',issued+90,'query',q);
 result:=loxada_link.receive_merch_analytics('merch-v3-classroom',payload);
 if result->>'status'<>'accepted' or result->>'request_id'<>payload->>'request_id' or result->>'query_hash'<>encode(sha256(convert_to(q::text,'UTF8')),'hex') or result->'report'->>'coverage'<>'unreconciled' then raise exception 'response scope';end if;
 begin perform loxada_link.receive_merch_analytics('anime-v3-classroom',payload);exception when insufficient_privilege then denied:=true;end;
 if not denied then raise exception 'wrong peer accepted';end if;
 denied:=false;
 begin perform loxada_link.receive_merch_analytics('merch-v3-classroom',payload||jsonb_build_object('role','buyer'));exception when insufficient_privilege then denied:=true;end;
 if not denied then raise exception 'buyer assertion accepted';end if;
 denied:=false;
 begin perform loxada_link.receive_merch_analytics('merch-v3-classroom',payload||jsonb_build_object('issued',issued-100,'expires',issued-10));exception when insufficient_privilege then denied:=true;end;
 if not denied then raise exception 'expired assertion accepted';end if;
end$$;
select 'passed: HQ analytical handler query binding, wrong-peer denial, buyer denial, expiry' result;
rollback;