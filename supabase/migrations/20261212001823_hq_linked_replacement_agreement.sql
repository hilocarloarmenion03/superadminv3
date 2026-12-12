-- FR-13/28 P10 I04/I05/I19: a new linked agreement requires fresh authority after reconciled termination.
do $guard$ begin if md5(pg_get_functiondef('loxada_hq.reserve_procurement(uuid,uuid,uuid,text,timestamp with time zone)'::regprocedure)) <> '1207a8d36624d5da9be43d65ede86868' then raise exception 'concurrent shared definition change';end if;
if md5(pg_get_functiondef('loxada_hq.try_standing_procurement(uuid)'::regprocedure)) <> 'bee84da8896814e761a0fd3ddde33bdc' then raise exception 'concurrent shared definition change';end if;
if md5(pg_get_functiondef('loxada_link.receive_intent(text,jsonb)'::regprocedure)) <> 'cb3ec20bd7a678f93c5fddf484ad69de' then raise exception 'concurrent shared definition change';end if;
if md5(pg_get_functiondef('hq_procurement_workspace()'::regprocedure)) <> 'c2ff03a96d2602411c783113b43adf54' then raise exception 'concurrent shared definition change';end if; end $guard$;
alter table loxada_hq.procurement_intent add column predecessor_termination_id uuid references loxada_hq.merch_exposure_release(request_id);
create index procurement_replacement_termination on loxada_hq.procurement_intent(predecessor_termination_id) where predecessor_termination_id is not null;
CREATE OR REPLACE FUNCTION loxada_link.receive_intent(p_peer text, p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare i loxada_hq.procurement_intent%rowtype; rid uuid; qty bigint; cost bigint; ver integer; sup uuid; sku uuid; source_id uuid; k text;scope_hash text;valid_until timestamptz;advance_amount bigint:=0;credit_cap bigint:=0;credit_hash text;fixed_fee bigint;recover_unused boolean:=false;predecessor uuid;
begin
 if p ? 'predecessor_termination_id' then
  if jsonb_typeof(p->'predecessor_termination_id') is distinct from 'string' then raise exception 'invalid predecessor termination';end if;
  predecessor:=(p->>'predecessor_termination_id')::uuid;p:=p-'predecessor_termination_id';
 end if;
 if p ? 'recover_unused_advance' then
  if p->'recover_unused_advance' is distinct from 'true'::jsonb then raise exception 'invalid advance recovery terms';end if;recover_unused:=true;p:=p-'recover_unused_advance';end if;
 if p ? 'fixed_fee_minor' then
  if jsonb_typeof(p->'fixed_fee_minor') is distinct from 'string' or coalesce(p->>'fixed_fee_minor','') !~ '^[1-9][0-9]{0,14}$' or p->'unit_cost_minor' is distinct from 'null'::jsonb then raise exception 'invalid fixed fee terms';end if;
  fixed_fee:=(p->>'fixed_fee_minor')::bigint;p:=p-'fixed_fee_minor';
 end if;
 if p ? 'credit_limit_minor' or p ? 'credit_terms_hash' then
 if not(p ?& array['credit_limit_minor','credit_terms_hash']) or jsonb_typeof(p->'credit_limit_minor') is distinct from 'string' or coalesce(p->>'credit_limit_minor','') !~ '^[1-9][0-9]{0,18}$' or coalesce(p->>'credit_terms_hash','') !~ '^[0-9a-f]{64}$' then raise exception 'invalid credit terms';end if;
 credit_cap:=(p->>'credit_limit_minor')::bigint;credit_hash:=p->>'credit_terms_hash';p:=p-'credit_limit_minor'-'credit_terms_hash';
 end if;
 if p ? 'advance_minor' then
  if jsonb_typeof(p->'advance_minor') is distinct from 'string' or coalesce(p->>'advance_minor','') !~ '^(0|[1-9][0-9]{0,18})$' then raise exception 'invalid advance';end if;
  advance_amount:=(p->>'advance_minor')::bigint;
  p:=p-'advance_minor';
 end if;
 if p_peer<>'merch-v3-classroom' or (select count(*) from jsonb_object_keys(p)) not in (8,10) or not(p ?& array['intent_id','version','supplier_id','sku_id','quantity','unit_cost_minor','currency','evidence_hash']) or p->>'currency' is distinct from 'PHP' or coalesce(p->>'evidence_hash','')!~'^[0-9a-f]{64}$' then raise exception 'bad intent';end if;
 if p ? 'routine_scope_hash' or p ? 'quote_valid_until' then
 if (select count(*) from jsonb_object_keys(p))<>10 or not(p ?& array['routine_scope_hash','quote_valid_until']) or coalesce(p->>'routine_scope_hash','')!~'^[0-9a-f]{64}$' or p->>'quote_valid_until' is null then raise exception 'invalid recurring scope';end if;
 scope_hash:=p->>'routine_scope_hash';valid_until:=(p->>'quote_valid_until')::timestamptz;
 elsif (select count(*) from jsonb_object_keys(p))<>8 then raise exception 'unknown intent field';end if;
 foreach k in array array['quantity','unit_cost_minor'] loop if k='unit_cost_minor' and fixed_fee is not null then continue;end if;if jsonb_typeof(p->k) is distinct from 'string' or coalesce(p->>k,'')!~'^[1-9][0-9]{0,18}$' then raise exception 'bad amount';end if;end loop;
 source_id:=(p->>'intent_id')::uuid;ver:=(p->>'version')::integer;sup:=(p->>'supplier_id')::uuid;sku:=(p->>'sku_id')::uuid;qty:=(p->>'quantity')::bigint;cost:=(p->>'unit_cost_minor')::bigint;
 if predecessor is not null and not exists(select 1 from loxada_hq.merch_exposure_release a join loxada_hq.merch_termination_request r on r.id=a.request_id and r.outcome='terminated' join loxada_hq.authority_hold h on h.id=a.hold_id join loxada_hq.procurement_intent old on old.id=h.intent_id where a.request_id=predecessor and old.source_namespace=p_peer and old.supplier_key=sup and old.sku_key=sku) then raise exception 'replacement requires reconciled original termination and same supplier/SKU';end if;
 insert into loxada_hq.procurement_intent(source_namespace,source_intent_id,source_version,supplier_key,sku_key,quantity,unit_cost_minor,currency,evidence_hash,routine_scope_hash,quote_valid_until,advance_minor,credit_limit_minor,credit_terms_hash,fixed_fee_minor,recover_unused_advance,predecessor_termination_id) values(p_peer,source_id,ver,sup,sku,qty,cost,'PHP',p->>'evidence_hash',scope_hash,valid_until,advance_amount,credit_cap,credit_hash,fixed_fee,recover_unused,predecessor) on conflict(source_namespace,source_intent_id,source_version) do nothing returning id into rid;
 if rid is null then
  select * into strict i from loxada_hq.procurement_intent where source_namespace=p_peer and source_intent_id=source_id and source_version=ver;
  if (i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.currency,i.evidence_hash,i.routine_scope_hash,i.quote_valid_until,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance,i.predecessor_termination_id) is distinct from (sup,sku,qty,cost,'PHP'::text,p->>'evidence_hash',scope_hash,valid_until,advance_amount,credit_cap,credit_hash,fixed_fee,recover_unused,predecessor) then raise exception 'intent conflict';end if;
  rid:=i.id;
 end if;
 perform loxada_hq.try_standing_procurement(rid);
 return jsonb_build_object('status','accepted','intent_id',source_id,'hq_intent_id',rid);
end $function$;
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
 if i.predecessor_termination_id is not null then
  perform 1 from loxada_hq.merch_exposure_release where request_id=i.predecessor_termination_id for update;
  if not found or exists(select 1 from loxada_hq.procurement_intent x join loxada_hq.authority_hold ah on ah.intent_id=x.id where x.predecessor_termination_id=i.predecessor_termination_id and ah.state in('reserved','bound')) then raise exception 'replacement already under authority';end if;
 end if;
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
 if i.predecessor_termination_id is not null or i.source_namespace<>'merch-v3-classroom' or i.routine_scope_hash is null or i.quote_valid_until<=clock_timestamp() then return null;end if;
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
 'requests',coalesce((select jsonb_agg(to_jsonb(x) order by x.created_at desc,x.id) from (select i.id,i.source_intent_id,i.source_version,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.amount_minor,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance,i.currency,i.evidence_hash,i.predecessor_termination_id,i.routine_scope_hash,i.quote_valid_until,i.created_at,h.standing_policy_id,h.id hold_id,h.state,h.expires_at,t.disposition,t.received_at from loxada_hq.procurement_intent i left join loxada_hq.authority_hold h on h.intent_id=i.id left join loxada_hq.terminal_receipt t on t.hold_id=h.id where i.source_namespace='merch-v3-classroom' order by i.created_at desc limit 100) x),'[]'));
end$function$;