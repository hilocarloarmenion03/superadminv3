-- P10 / I05 / I19 / CMD34: original authorization remains immutable; release only exact unearned scope on reconciled outcome.
do $guard$ begin if md5(pg_get_functiondef('loxada_hq.reserve_procurement(uuid,uuid,uuid,text,timestamp with time zone)'::regprocedure)) <> '0bea864c325f71d4f390ad8b39ba4814' then raise exception 'concurrent shared definition change';end if;
if md5(pg_get_functiondef('loxada_hq.record_merch_termination_outcome(jsonb,jsonb)'::regprocedure)) <> '1f13306811797a2e746618873340d5b4' then raise exception 'concurrent shared definition change';end if;
if md5(pg_get_functiondef('loxada_hq.try_standing_procurement(uuid)'::regprocedure)) <> '341123ae454b1b0269047e2cced84471' then raise exception 'concurrent shared definition change';end if;
if md5(pg_get_functiondef('hq_procurement_workspace()'::regprocedure)) <> '60b76b6f69347624fa9864e3dabf07b1' then raise exception 'concurrent shared definition change';end if;
 if exists(select 1 from loxada_hq.merch_termination_request where outcome='terminated') then raise exception 'historical termination requires separately verified reconciliation';end if;
end $guard$;
create table loxada_hq.merch_exposure_release(
 request_id uuid primary key references loxada_hq.merch_termination_request(id),
 hold_id uuid not null unique references loxada_hq.authority_hold(id),
 original_minor bigint not null check(original_minor>0),surviving_minor bigint not null check(surviving_minor>=0),
 released_minor bigint not null check(released_minor>0),
 source_effective_at timestamptz not null,reconciled_at timestamptz not null default clock_timestamp(),
 check(original_minor::numeric=surviving_minor::numeric+released_minor)
);
alter table loxada_hq.merch_exposure_release enable row level security;
revoke all on loxada_hq.merch_exposure_release from public,anon,authenticated,service_role;
create or replace view loxada_hq.budget_exposure as
 select b.id,b.limit_minor,
 coalesce(sum(h.amount_minor) filter(where h.state='reserved'),0::numeric) reserved_minor,
 coalesce(sum(h.amount_minor-coalesce(a.released_minor,0)) filter(where h.state='bound'),0::numeric) bound_minor,
 b.limit_minor::numeric-coalesce(sum(h.amount_minor-case when h.state='bound' then coalesce(a.released_minor,0) else 0 end) filter(where h.state in('reserved','bound')),0::numeric) available_minor,
 coalesce(sum(h.amount_minor) filter(where h.state='bound'),0::numeric) original_bound_minor,
 coalesce(sum(a.released_minor) filter(where h.state='bound'),0::numeric) released_minor
 from loxada_hq.budget b left join loxada_hq.authority_hold h on h.budget_id=b.id left join loxada_hq.merch_exposure_release a on a.hold_id=h.id group by b.id,b.limit_minor;
revoke all on loxada_hq.budget_exposure from public,anon,authenticated,service_role;
create or replace function loxada_hq.record_merch_termination_outcome(p jsonb,v jsonb) returns void language plpgsql set search_path=pg_catalog as $$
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
  select * into strict i from loxada_hq.procurement_intent where id=h.intent_id;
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
end $$;
CREATE OR REPLACE FUNCTION loxada_hq.reserve_procurement(p_actor uuid, p_budget uuid, p_intent uuid, p_operation text, p_expiry timestamp with time zone)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'loxada_hq'
AS $function$
declare b loxada_hq.budget%rowtype; i loxada_hq.procurement_intent%rowtype; h loxada_hq.authority_hold%rowtype; result uuid; occupied numeric;
begin
 perform 1 from loxada_hq.account where id=p_actor and active and role='executive' for update;
 if not found then raise exception 'executive authority required' using errcode='42501'; end if;
 select * into strict b from loxada_hq.budget where id=p_budget for update;
 select * into strict i from loxada_hq.procurement_intent where id=p_intent for update;
 select * into h from loxada_hq.authority_hold where approved_by=p_actor and operation_key=p_operation;
 if found then
  if (h.budget_id,h.intent_id,h.expires_at) is distinct from (p_budget,p_intent,p_expiry) then raise exception 'authorization key conflict'; end if;
  return h.id;
 end if;
 if b.department<>'merchandise' or i.source_namespace<>'merch-v3-classroom' or i.currency<>b.currency or b.valid_from>clock_timestamp() or b.valid_to<=clock_timestamp() or p_expiry<=clock_timestamp() or p_expiry>b.valid_to then raise exception 'authorization scope or time invalid'; end if;
 if exists(select 1 from loxada_hq.authority_hold where intent_id=p_intent) then raise exception 'intent already authorized'; end if;
 select reserved_minor+bound_minor into strict occupied from loxada_hq.budget_exposure where id=p_budget;
 if occupied+i.amount_minor>b.limit_minor then raise exception 'insufficient budget'; end if;
 insert into loxada_hq.authority_hold(budget_id,intent_id,approved_by,operation_key,amount_minor,expires_at) values(p_budget,p_intent,p_actor,p_operation,i.amount_minor,p_expiry) returning id into result;
 return result;
end $function$;
CREATE OR REPLACE FUNCTION loxada_hq.try_standing_procurement(p_intent uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare i loxada_hq.procurement_intent;sp loxada_hq.procurement_standing_policy;b loxada_hq.budget;h uuid;chosen uuid;approver uuid;budget_key uuid;expiry timestamptz;occupied numeric;
begin
 select * into strict i from loxada_hq.procurement_intent where id=p_intent;
 if i.source_namespace<>'merch-v3-classroom' or i.routine_scope_hash is null or i.quote_valid_until<=clock_timestamp() then return null;end if;
 select id into h from loxada_hq.authority_hold where intent_id=i.id;if found then return h;end if;
 select case when count(*)=1 then min(id::text)::uuid end into chosen from loxada_hq.procurement_standing_policy where scope_hash=i.routine_scope_hash and revoked_at is null and valid_until>clock_timestamp();
 if chosen is null then return null;end if;
 select approved_by,budget_id into approver,budget_key from loxada_hq.procurement_standing_policy where id=chosen;
 perform 1 from loxada_hq.account where id=approver and active and role='executive' for update;if not found then return null;end if;
 select * into strict b from loxada_hq.budget where id=budget_key for update;
 select * into strict sp from loxada_hq.procurement_standing_policy where id=chosen for update;
 select * into strict i from loxada_hq.procurement_intent where id=p_intent for update;
 select id into h from loxada_hq.authority_hold where intent_id=i.id;if found then return h;end if;
 expiry:=least(sp.valid_until,b.valid_to,i.quote_valid_until);
 if sp.revoked_at is not null or sp.valid_until<=clock_timestamp() or sp.scope_hash is distinct from i.routine_scope_hash or b.department<>'merchandise' or b.currency<>i.currency or b.valid_from>clock_timestamp() or expiry<=clock_timestamp() or not exists(select 1 from loxada_hq.procurement_intent t where t.id=sp.template_intent_id and (t.supplier_key,t.sku_key,t.quantity,t.unit_cost_minor,t.routine_scope_hash,t.advance_minor,t.credit_limit_minor,t.credit_terms_hash,t.fixed_fee_minor,t.recover_unused_advance) is not distinct from (i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.routine_scope_hash,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance)) then return null;end if;
 select reserved_minor+bound_minor into strict occupied from loxada_hq.budget_exposure where id=b.id;
 if occupied+i.amount_minor>b.limit_minor then return null;end if;
 h:=loxada_hq.reserve_procurement(sp.approved_by,b.id,i.id,'standing:'||sp.id||':'||i.id,expiry);
 update loxada_hq.authority_hold set standing_policy_id=sp.id where id=h;
 return h;
end$function$;
CREATE OR REPLACE FUNCTION public.hq_procurement_workspace()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
declare actor uuid;
begin
 actor:=loxada_hq.executive_actor();
 return jsonb_build_object(
 'termination_requests',coalesce((select jsonb_agg(to_jsonb(x) order by x.received_at desc) from (select r.id,r.request_payload,r.request_hash,r.decision,r.decision_evidence,r.decided_at,r.expires_at,r.outcome,r.outcome_at,a.released_minor,a.surviving_minor,a.reconciled_at from loxada_hq.merch_termination_request r left join loxada_hq.merch_exposure_release a on a.request_id=r.id order by r.received_at desc limit 100)x),'[]'),
 'budgets',coalesce((select jsonb_agg(to_jsonb(x) order by x.valid_from desc,x.id) from (select b.id,b.label,b.limit_minor,b.valid_from,b.valid_to,e.reserved_minor,e.bound_minor,e.available_minor,e.original_bound_minor,e.released_minor from loxada_hq.budget b join loxada_hq.budget_exposure e on e.id=b.id where b.department='merchandise' order by b.valid_from desc limit 100) x),'[]'),
 'standing_policies',coalesce((select jsonb_agg(to_jsonb(s) order by s.approved_at desc) from (select sp.id,sp.budget_id,sp.template_intent_id,sp.evidence,sp.valid_until,sp.revoked_at,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance from loxada_hq.procurement_standing_policy sp join loxada_hq.procurement_intent i on i.id=sp.template_intent_id order by sp.approved_at desc limit 100)s),'[]'),
 'requests',coalesce((select jsonb_agg(to_jsonb(x) order by x.created_at desc,x.id) from (select i.id,i.source_intent_id,i.source_version,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.amount_minor,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance,i.currency,i.evidence_hash,i.routine_scope_hash,i.quote_valid_until,i.created_at,h.standing_policy_id,h.id hold_id,h.state,h.expires_at,t.disposition,t.received_at from loxada_hq.procurement_intent i left join loxada_hq.authority_hold h on h.intent_id=i.id left join loxada_hq.terminal_receipt t on t.hold_id=h.id where i.source_namespace='merch-v3-classroom' order by i.created_at desc limit 100) x),'[]'));
end$function$;