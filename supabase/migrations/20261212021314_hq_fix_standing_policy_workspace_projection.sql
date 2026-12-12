-- FR-HQ03 / CMD34: include the standing-policy approval timestamp used by the workspace ordering.
do $guard$
begin
 if md5(pg_get_functiondef('public.hq_procurement_workspace()'::regprocedure)) <> 'edd58e983efd7140967dfef275705c71' then
  raise exception 'concurrent shared definition change';
 end if;
end
$guard$;

create or replace function public.hq_procurement_workspace()
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog
as $function$
declare actor uuid;
begin
 actor:=loxada_hq.executive_actor();
 return jsonb_build_object(
  'termination_requests',coalesce((
   select jsonb_agg(to_jsonb(x) order by x.received_at desc)
   from (
    select r.id,r.request_payload,r.request_hash,r.received_at,r.decision,r.decision_evidence,r.decided_at,r.expires_at,r.outcome,r.outcome_at,a.released_minor,a.surviving_minor,a.reconciled_at
    from loxada_hq.merch_termination_request r
    left join loxada_hq.merch_exposure_release a on a.request_id=r.id
    order by r.received_at desc
    limit 100
   ) x
  ),'[]'),
  'budgets',coalesce((
   select jsonb_agg(to_jsonb(x) order by x.valid_from desc,x.id)
   from (
    select b.id,b.label,b.limit_minor,b.valid_from,b.valid_to,e.reserved_minor,e.bound_minor,e.available_minor,e.original_bound_minor,e.released_minor
    from loxada_hq.budget b
    join loxada_hq.budget_exposure e on e.id=b.id
    where b.department='merchandise'
    order by b.valid_from desc
    limit 100
   ) x
  ),'[]'),
  'standing_policies',coalesce((
   select jsonb_agg(to_jsonb(s) order by s.approved_at desc)
   from (
    select sp.id,sp.budget_id,sp.template_intent_id,sp.scope_hash,sp.evidence,sp.approved_at,sp.valid_until,sp.revoked_at,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance
    from loxada_hq.procurement_standing_policy sp
    join loxada_hq.procurement_intent i on i.id=sp.template_intent_id
    order by sp.approved_at desc
    limit 100
   ) s
  ),'[]'),
  'requests',coalesce((
   select jsonb_agg(to_jsonb(x) order by x.created_at desc,x.id)
   from (
    select i.id,i.source_intent_id,i.source_version,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.amount_minor,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance,i.currency,i.evidence_hash,i.predecessor_termination_id,i.routine_scope_hash,i.quote_valid_until,i.created_at,h.standing_policy_id,h.id hold_id,h.state,h.expires_at,t.disposition,t.received_at
    from loxada_hq.procurement_intent i
    left join loxada_hq.authority_hold h on h.intent_id=i.id
    left join loxada_hq.terminal_receipt t on t.hold_id=h.id
    where i.source_namespace='merch-v3-classroom'
    order by i.created_at desc
    limit 100
   ) x
  ),'[]')
 );
end
$function$;
