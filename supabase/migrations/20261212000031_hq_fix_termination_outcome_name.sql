CREATE OR REPLACE FUNCTION loxada_hq.record_merch_termination_outcome(p jsonb, v jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare r loxada_hq.merch_termination_request;v_outcome text;at_time timestamptz;
begin
 select * into strict r from loxada_hq.merch_termination_request where id=(p->>'request_id')::uuid for update;
 v_outcome:=v->>'outcome';at_time:=(v->>'outcome_at')::timestamptz;
 if (v->>'request_id',v->>'request_hash',p->>'decision') is distinct from (r.id::text,r.request_hash,r.decision) or v_outcome is null or at_time is null or at_time<r.decided_at or at_time>clock_timestamp()+interval '15 seconds' or not ((r.decision='approved' and (v_outcome='stale' or (v_outcome='terminated' and at_time<=r.expires_at))) or (r.decision='declined' and v_outcome='declined')) then raise exception 'termination outcome mismatch';end if;
 if r.outcome is not null then if (r.outcome,r.outcome_at) is distinct from (v_outcome,at_time) then raise exception 'termination outcome conflict';end if;return;end if;
 update loxada_hq.merch_termination_request set outcome=v_outcome,outcome_at=at_time where id=r.id;
end $function$;