-- P10 / FR-13 / FR-28 / I19: exact, mutually agreed termination of unearned accepted-unit supply only.
do $guard$ begin if md5(pg_get_functiondef('loxada_link.dispatch(text,text,jsonb)'::regprocedure)) <> 'a1eef2be6642f40e53ae38c0498d5ce3' then raise exception 'concurrent shared definition change';end if;
if md5(pg_get_functiondef('hq_procurement_command(text,jsonb)'::regprocedure)) <> 'cd6b2c50438cc48480ee051af0e34e45' then raise exception 'concurrent shared definition change';end if;
if md5(pg_get_functiondef('loxada_link.on_result(loxada_link.job,jsonb)'::regprocedure)) <> 'f162bc6304049d0878ea57635828bb0c' then raise exception 'concurrent shared definition change';end if;
if md5(pg_get_functiondef('hq_procurement_workspace()'::regprocedure)) <> '79065457c6650b00788a982b7d3c420d' then raise exception 'concurrent shared definition change';end if; end $guard$;
create table loxada_hq.merch_termination_request(
 id uuid primary key,hold_id uuid not null references loxada_hq.authority_hold(id),request_payload jsonb not null,request_hash text not null check(request_hash ~ '^[a-f0-9]{64}$'),received_at timestamptz not null default clock_timestamp(),
 decision text check(decision in('approved','declined')),decision_evidence text,decided_by uuid references loxada_hq.account(id),decided_at timestamptz,expires_at timestamptz,
 outcome text check(outcome in('terminated','stale','declined')),outcome_at timestamptz,
 check((decision is null and decision_evidence is null and decided_by is null and decided_at is null and expires_at is null) or (decision is not null and decision_evidence is not null and decided_by is not null and decided_at is not null and expires_at is not null and expires_at>decided_at)),
 check((outcome is null)=(outcome_at is null)),check(outcome is null or (decision='approved' and outcome in('terminated','stale')) or (decision='declined' and outcome='declined'))
);
create unique index merch_one_terminated_hold on loxada_hq.merch_termination_request(hold_id) where outcome='terminated';
alter table loxada_hq.merch_termination_request enable row level security;
revoke all on loxada_hq.merch_termination_request from public,anon,authenticated,service_role;
create function loxada_link.receive_merch_termination(p_peer text,p jsonb) returns jsonb language plpgsql set search_path=pg_catalog as $$
declare k uuid;h uuid;i loxada_hq.procurement_intent;r loxada_hq.merch_termination_request;qty bigint;gross bigint;hash text;
begin
 if p_peer<>'merch-v3-classroom' or jsonb_typeof(p) is distinct from 'object' or (select count(*) from jsonb_object_keys(p))<>9 or not(p ?& array['request_id','hold_id','commitment_id','accepted_quantity','earned_minor','reason','supplier_acceptance','original_evidence_hash','no_additional_compensation']) or p->'no_additional_compensation' is distinct from 'true'::jsonb then raise exception 'invalid termination request';end if;
 k:=(p->>'request_id')::uuid;h:=(p->>'hold_id')::uuid;qty:=(p->>'accepted_quantity')::bigint;gross:=(p->>'earned_minor')::bigint;
 if k is null or h is null or qty is null or qty<0 or gross is null or gross<0 or coalesce(length(btrim(p->>'reason')),0) not between 1 and 500 or coalesce(length(btrim(p->>'supplier_acceptance')),0) not between 1 and 500 then raise exception 'invalid termination evidence';end if;
 hash:=encode(sha256(convert_to(p::text,'UTF8')),'hex');
 select i0.* into i from loxada_hq.procurement_intent i0 join loxada_hq.authority_hold ah on ah.intent_id=i0.id and ah.id=h and ah.state='bound' join loxada_hq.terminal_receipt t on t.hold_id=ah.id and t.disposition='bound' and t.commitment_key=(p->>'commitment_id')::uuid where i0.source_namespace=p_peer for update of ah;
 if not found or i.evidence_hash is distinct from p->>'original_evidence_hash' or i.fixed_fee_minor is not null or i.advance_minor<>0 or i.credit_limit_minor<>0 or qty>=i.quantity or gross::numeric<>qty::numeric*i.unit_cost_minor then raise exception 'termination outside exact original scope';end if;
 select * into r from loxada_hq.merch_termination_request where id=k;
 if found then if r.request_payload is distinct from p then raise exception 'termination request conflict';end if;return jsonb_build_object('status','accepted','request_id',k,'request_hash',hash);end if;
 if exists(select 1 from loxada_hq.merch_termination_request where hold_id=h and (outcome is null or outcome='terminated')) then raise exception 'previous termination still outstanding';end if;
 insert into loxada_hq.merch_termination_request(id,hold_id,request_payload,request_hash) values(k,h,p,hash);
 return jsonb_build_object('status','accepted','request_id',k,'request_hash',hash);
end $$;
create function loxada_hq.decide_merch_termination(actor uuid,op text,p jsonb) returns uuid language plpgsql set search_path=pg_catalog as $$
declare r loxada_hq.merch_termination_request;v_decision text;ev text;expiry timestamptz;
begin
 perform 1 from loxada_hq.account where id=actor and role='executive' and active for update;if not found then raise exception 'executive authority required' using errcode='42501';end if;
 if op not in('approve_termination','decline_termination') then raise exception 'invalid decision';end if;
 select * into strict r from loxada_hq.merch_termination_request where id=(p->>'id')::uuid for update;
 v_decision:=case when op='approve_termination' then 'approved' else 'declined' end;ev:=btrim(p->>'evidence');expiry:=(p->>'expires_at')::timestamptz;
 if r.request_hash is distinct from p->>'evidence_hash' or coalesce(length(ev),0) not between 1 and 500 or expiry is null then raise exception 'exact reviewed termination required';end if;
 if r.decision is not null then if (r.decision,r.decision_evidence,r.decided_by,r.expires_at) is distinct from (v_decision,ev,actor,expiry) then raise exception 'termination decision conflict';end if;return r.id;end if;
 if expiry<=clock_timestamp() then raise exception 'termination decision expired';end if;
 update loxada_hq.merch_termination_request set decision=v_decision,decision_evidence=ev,decided_by=actor,decided_at=clock_timestamp(),expires_at=expiry where id=r.id returning * into r;
 perform loxada_link.enqueue('merch-v3-classroom','authority.termination_decision',r.id::text,jsonb_build_object('request_id',r.id,'request_hash',r.request_hash,'decision',r.decision,'evidence',r.decision_evidence,'decided_at',r.decided_at,'expires_at',r.expires_at));
 return r.id;
end $$;
create function loxada_hq.record_merch_termination_outcome(p jsonb,v jsonb) returns void language plpgsql set search_path=pg_catalog as $$
declare r loxada_hq.merch_termination_request;outcome text;at_time timestamptz;
begin
 select * into strict r from loxada_hq.merch_termination_request where id=(p->>'request_id')::uuid for update;
 outcome:=v->>'outcome';at_time:=(v->>'outcome_at')::timestamptz;
 if (v->>'request_id',v->>'request_hash',p->>'decision') is distinct from (r.id::text,r.request_hash,r.decision) or outcome is null or at_time is null or at_time<r.decided_at or at_time>clock_timestamp()+interval '15 seconds' or not ((r.decision='approved' and (outcome='stale' or (outcome='terminated' and at_time<=r.expires_at))) or (r.decision='declined' and outcome='declined')) then raise exception 'termination outcome mismatch';end if;
 if r.outcome is not null then if (r.outcome,r.outcome_at) is distinct from (outcome,at_time) then raise exception 'termination outcome conflict';end if;return;end if;
 update loxada_hq.merch_termination_request set outcome=record_merch_termination_outcome.outcome,outcome_at=at_time where id=r.id;
end $$;
revoke all on function loxada_link.receive_merch_termination(text,jsonb),loxada_hq.decide_merch_termination(uuid,text,jsonb),loxada_hq.record_merch_termination_outcome(jsonb,jsonb) from public,anon,authenticated,service_role;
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
 when 'authority.termination_request' then return loxada_link.receive_merch_termination(p_peer,p_payload);
 when 'authority.intent' then return loxada_link.receive_intent(p_peer,p_payload);
 when 'authority.terminal' then return loxada_link.receive_terminal(p_peer,p_payload);
 when 'analytics.query' then return loxada_link.receive_merch_analytics(p_peer,p_payload);
 when 'warehouse.manifest' then return loxada_link.receive_merch_manifest(p_peer,p_payload);
 when 'refund.routine_used' then return loxada_link.receive_routine_cancel_usage(p_peer,p_payload);
 when 'refund.request' then return loxada_link.receive_refund_request(p_peer,p_payload);
 when 'refund.terminal' then return loxada_link.receive_refund_terminal(p_peer,p_payload);
 when 'warehouse.period' then return loxada_link.receive_period_revision(p_peer,p_payload);
 else null;end case;
 end if;raise exception 'operation unavailable' using errcode='22023';
end$function$;
CREATE OR REPLACE FUNCTION loxada_link.on_result(p_job loxada_link.job, p_result jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
begin
 if p_job.operation='authority.termination_decision' and p_result->>'status'='accepted' then
  perform loxada_hq.record_merch_termination_outcome(p_job.payload,p_result);
 end if;
 if p_job.operation='ping' and p_result->>'status'='accepted' and p_result->>'peer' is distinct from p_job.peer then raise exception 'peer response mismatch';end if;
 if p_job.operation='authority.grant' and p_result->>'status'='accepted' and p_result->>'hold_id' is distinct from p_job.payload->>'hold_id' then raise exception 'grant response mismatch';end if;
 if p_job.operation='customer.terms' and p_result->>'status'='accepted' then
 if (p_result->>'terms_id',p_result->>'revision',p_result->>'terms_hash') is distinct from (p_job.payload->>'terms_id',p_job.payload->>'revision',p_job.payload->>'terms_hash') then raise exception 'terms acknowledgement mismatch';end if;
 update loxada_hq.customer_terms set acknowledged_at=coalesce(acknowledged_at,clock_timestamp()) where id=(p_job.payload->>'terms_id')::uuid and terms_hash=p_result->>'terms_hash';
 if not found then raise exception 'terms publication missing';end if;
 end if;
 if p_job.operation='refund.routine_policy' and p_result->>'status'='accepted' then
 if (p_result->>'policy_id',p_result->>'approval_hash') is distinct from (p_job.payload->>'policy_id',p_job.payload->>'approval_hash') then raise exception 'routine policy acknowledgement mismatch';end if;
 update loxada_hq.routine_cancel_policy set acknowledged_at=coalesce(acknowledged_at,clock_timestamp()) where id=(p_job.payload->>'policy_id')::uuid and approval_hash=p_result->>'approval_hash';
 if not found then raise exception 'routine policy missing';end if;
 end if;
 if p_job.operation='refund.revoke_routine_policy' and p_result->>'status'='accepted' then
 if (p_result->>'policy_id',(p_result->>'revoked_at')::timestamptz,p_result->>'reason_hash') is distinct from (p_job.payload->>'policy_id',(p_job.payload->>'revoked_at')::timestamptz,p_job.payload->>'reason_hash') then raise exception 'routine revocation acknowledgement mismatch';end if;
 update loxada_hq.routine_cancel_policy set revocation_ack_at=coalesce(revocation_ack_at,clock_timestamp()) where id=(p_job.payload->>'policy_id')::uuid and revoked_at=(p_result->>'revoked_at')::timestamptz;
 if not found then raise exception 'routine policy missing';end if;
 end if;
 if p_job.operation='refund.grant' and p_result->>'status'='accepted' and p_result->>'authority_id' is distinct from p_job.payload->>'authority_id' then raise exception 'refund grant response mismatch';end if;
 if p_job.operation='refund.delegation' and p_result->>'status'='accepted' and p_result->>'delegation_id' is distinct from p_job.payload->>'delegation_id' then raise exception 'delegation response mismatch';end if;
 if p_job.operation='refund.revoke_delegation' and p_result->>'status'='accepted' then
 if (p_result->>'delegation_id', (p_result->>'revoked_at')::timestamptz,p_result->>'reason_hash') is distinct from (p_job.payload->>'delegation_id',(p_job.payload->>'revoked_at')::timestamptz,p_job.payload->>'reason_hash') then raise exception 'revocation receipt mismatch';end if;
 update loxada_hq.finance_review_delegation set revocation_ack_at=coalesce(revocation_ack_at,clock_timestamp()) where id=(p_job.payload->>'delegation_id')::uuid and revoked_at=(p_job.payload->>'revoked_at')::timestamptz;
 if not found then raise exception 'revocation receipt missing source';end if;
 end if;
end $function$;
CREATE OR REPLACE FUNCTION public.hq_procurement_command(p_action text, p_data jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
declare actor uuid;k uuid;v_from timestamptz;v_to timestamptz;amt bigint;label_value text;result uuid;b loxada_hq.budget;
begin
 actor:=loxada_hq.executive_actor();
 if jsonb_typeof(p_data) is distinct from 'object' or length(p_data::text)>8000 then raise exception 'invalid input';end if;
 k:=(p_data->>'key')::uuid;
 if p_action in('approve_termination','decline_termination') then return loxada_hq.decide_merch_termination(actor,p_action,p_data);
 elsif p_action in('approve_standing','revoke_standing') then return loxada_hq.manage_standing_procurement(actor,p_action,p_data);
 elsif p_action='create_budget' then
  label_value:=trim(p_data->>'label');amt:=(p_data->>'amount_minor')::bigint;v_from:=(p_data->>'valid_from')::timestamptz;v_to:=(p_data->>'valid_to')::timestamptz;
  if coalesce(length(label_value),0) not between 1 and 150 or amt is null or amt<=0 or v_from is null or v_to is null or v_to<=v_from or v_to<=clock_timestamp() then raise exception 'invalid budget';end if;
  insert into loxada_hq.budget(id,department,label,currency,limit_minor,approved_by,valid_from,valid_to) values(k,'merchandise',label_value,'PHP',amt,actor,v_from,v_to) on conflict(id) do nothing returning id into result;
  if result is null then select * into strict b from loxada_hq.budget where id=k;if (b.department,b.label,b.limit_minor,b.approved_by,b.valid_from,b.valid_to) is distinct from ('merchandise'::text,label_value,amt,actor,v_from,v_to) then raise exception 'budget key conflict';end if;result:=b.id;end if;
  return result;
 elsif p_action='authorize_intent' then
  if not exists(select 1 from loxada_hq.procurement_intent where id=(p_data->>'id')::uuid and evidence_hash=p_data->>'evidence_hash' and source_version=(p_data->>'version')::integer) then raise exception 'request changed';end if;
  return loxada_hq.reserve_procurement(actor,(p_data->>'budget_id')::uuid,(p_data->>'id')::uuid,k::text,(p_data->>'expires_at')::timestamptz);
 else raise exception 'invalid action';end if;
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
 'termination_requests',coalesce((select jsonb_agg(to_jsonb(x) order by x.received_at desc) from (select id,request_payload,request_hash,decision,decision_evidence,decided_at,expires_at,outcome,outcome_at from loxada_hq.merch_termination_request order by received_at desc limit 100)x),'[]'),
 'budgets',coalesce((select jsonb_agg(to_jsonb(x) order by x.valid_from desc,x.id) from (select b.id,b.label,b.limit_minor,b.valid_from,b.valid_to,e.reserved_minor,e.bound_minor,e.available_minor from loxada_hq.budget b join loxada_hq.budget_exposure e on e.id=b.id where b.department='merchandise' order by b.valid_from desc limit 100) x),'[]'),
 'standing_policies',coalesce((select jsonb_agg(to_jsonb(s) order by s.approved_at desc) from (select sp.id,sp.budget_id,sp.template_intent_id,sp.evidence,sp.valid_until,sp.revoked_at,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance from loxada_hq.procurement_standing_policy sp join loxada_hq.procurement_intent i on i.id=sp.template_intent_id order by sp.approved_at desc limit 100)s),'[]'),
 'requests',coalesce((select jsonb_agg(to_jsonb(x) order by x.created_at desc,x.id) from (select i.id,i.source_intent_id,i.source_version,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.amount_minor,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance,i.currency,i.evidence_hash,i.routine_scope_hash,i.quote_valid_until,i.created_at,h.standing_policy_id,h.id hold_id,h.state,h.expires_at,t.disposition,t.received_at from loxada_hq.procurement_intent i left join loxada_hq.authority_hold h on h.intent_id=i.id left join loxada_hq.terminal_receipt t on t.hold_id=h.id where i.source_namespace='merch-v3-classroom' order by i.created_at desc limit 100) x),'[]'));
end$function$;
-- Extend only the already enrolled Merchandise pair, without altering peers or secrets.
update loxada_link.peer_key set capabilities=array_append(capabilities,'authority.termination_request') where peer='merch-v3-classroom' and direction='receive' and enabled and not('authority.termination_request'=any(capabilities));
update loxada_link.peer_key set capabilities=array_append(capabilities,'authority.termination_decision') where peer='merch-v3-classroom' and direction='send' and enabled and not('authority.termination_decision'=any(capabilities));