-- Serialize late payable facts with the release using the original intent lock.
CREATE OR REPLACE FUNCTION loxada_hq.record_merch_termination_outcome(p jsonb, v jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare r loxada_hq.merch_termination_request;h loxada_hq.authority_hold;i loxada_hq.procurement_intent;t loxada_hq.terminal_receipt;
 bid uuid;hid uuid;v_outcome text;at_time timestamptz;earned bigint;released bigint;qty bigint;a loxada_hq.merch_exposure_release;
begin
 select q.hold_id,x.budget_id into strict hid,bid from loxada_hq.merch_termination_request q join loxada_hq.authority_hold x on x.id=q.hold_id where q.id=(p->>'request_id')::uuid;
 -- Same budget-first lock as reservation and original terminal reconciliation.
 perform 1 from loxada_hq.budget where id=bid for update;
 select * into strict h from loxada_hq.authority_hold where id=hid for update;
 select * into strict r from loxada_hq.merch_termination_request where id=(p->>'request_id')::uuid for update;
 v_outcome:=v->>'outcome';at_time:=(v->>'outcome_at')::timestamptz;
 if p is distinct from jsonb_build_object('request_id',r.id,'request_hash',r.request_hash,'decision',r.decision,'evidence',r.decision_evidence,'decided_at',r.decided_at,'expires_at',r.expires_at) or v->>'status' is distinct from 'accepted' or (v->>'request_id',v->>'request_hash') is distinct from (r.id::text,r.request_hash) or v_outcome is null or at_time is null or at_time<r.decided_at or at_time>clock_timestamp()+interval '15 seconds' or not coalesce((r.decision='approved' and (v_outcome='stale' or (v_outcome='terminated' and at_time<=r.expires_at))) or (r.decision='declined' and v_outcome='declined'),false) then raise exception 'termination outcome mismatch';end if;
 if r.outcome is not null then
  if (r.outcome,r.outcome_at) is distinct from (v_outcome,at_time) then raise exception 'termination outcome conflict';end if;
  if v_outcome='terminated' and not exists(select 1 from loxada_hq.merch_exposure_release where request_id=r.id and hold_id=h.id) then raise exception 'termination release evidence missing';end if;
  return;
 end if;
 if v_outcome='terminated' then
  select * into strict i from loxada_hq.procurement_intent where id=h.intent_id for update;
  select * into strict t from loxada_hq.terminal_receipt where hold_id=h.id;
  qty:=(r.request_payload->>'accepted_quantity')::bigint;earned:=(r.request_payload->>'earned_minor')::bigint;
  if h.state<>'bound' or h.amount_minor<>i.amount_minor or i.source_namespace<>'merch-v3-classroom' or i.fixed_fee_minor is not null or i.advance_minor<>0 or i.credit_limit_minor<>0 or i.unit_cost_minor is null or qty is null or qty<0 or qty>=i.quantity or earned is null or earned::numeric<>qty::numeric*i.unit_cost_minor or t.disposition<>'bound' or t.commitment_key::text is distinct from r.request_payload->>'commitment_id' or r.request_payload->>'hold_id' is distinct from h.id::text or r.request_payload->>'original_evidence_hash' is distinct from i.evidence_hash or r.request_payload->'no_additional_compensation' is distinct from 'true'::jsonb or t.source_terminal_at>at_time then raise exception 'release outside original authorized scope';end if;
  released:=h.amount_minor-earned;
  if released<=0 then raise exception 'no unearned exposure';end if;
  -- Accepted supply/payable facts already received must not contradict the agreed surviving scope.
  if coalesce((select sum(f.amount_minor) from loxada_dw.fact_supplier_payable f join loxada_dw.source_registry s on s.source_id=f.source_id where s.namespace=i.source_namespace and f.commitment_key=t.commitment_key::text),0)>earned then raise exception 'received payable evidence exceeds surviving obligation';end if;
  insert into loxada_hq.merch_exposure_release(request_id,hold_id,original_minor,surviving_minor,released_minor,source_effective_at) values(r.id,h.id,h.amount_minor,earned,released,at_time);
 end if;
 update loxada_hq.merch_termination_request set outcome=v_outcome,outcome_at=at_time where id=r.id;
end $function$;
create function loxada_dw.guard_terminated_merch_payable() returns trigger language plpgsql set search_path=pg_catalog as $$
declare i loxada_hq.procurement_intent; h uuid;cap bigint;namespace text;
begin
 select s.namespace into strict namespace from loxada_dw.source_registry s where s.source_id=new.source_id;
 if namespace<>'merch-v3-classroom' then return new;end if;
 select pi.* into i from loxada_hq.procurement_intent pi join loxada_hq.authority_hold ah on ah.intent_id=pi.id and ah.state='bound' join loxada_hq.terminal_receipt t on t.hold_id=ah.id and t.disposition='bound' where pi.source_namespace=namespace and t.commitment_key::text=new.commitment_key for update of pi;
 if not found then return new;end if;
 select a.surviving_minor into cap from loxada_hq.merch_exposure_release a join loxada_hq.authority_hold ah on ah.id=a.hold_id where ah.intent_id=i.id;
 if found and (not exists(select 1 from loxada_dw.dim_supplier s where s.source_id=new.source_id and s.supplier_sk=new.supplier_sk and s.supplier_key=i.supplier_key::text) or coalesce((select sum(x.amount_minor) from loxada_dw.fact_supplier_payable x where x.source_id=new.source_id and x.commitment_key=new.commitment_key),0)+new.amount_minor>cap) then raise exception 'payable exceeds reconciled termination scope';end if;
 return new;
end $$;
revoke all on function loxada_dw.guard_terminated_merch_payable() from public,anon,authenticated,service_role;
create trigger guard_terminated_merch_payable before insert on loxada_dw.fact_supplier_payable for each row execute function loxada_dw.guard_terminated_merch_payable();