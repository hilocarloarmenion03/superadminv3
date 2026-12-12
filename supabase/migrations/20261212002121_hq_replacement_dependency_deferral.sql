-- A valid early replacement intent awaits the predecessor outcome; do not strand it in rejected jobs.
do $guard$ begin if md5(pg_get_functiondef('loxada_hq.manage_standing_procurement(uuid,text,jsonb)'::regprocedure)) <> '7994c681fae76227eca8a352a12b8bb9' then raise exception 'concurrent shared definition change';end if;
if md5(pg_get_functiondef('loxada_link.receive_intent(text,jsonb)'::regprocedure)) <> '5d52cd7bb5cee1ba26fb50100fbb695c' then raise exception 'concurrent shared definition change';end if; end $guard$;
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
 if predecessor is not null and not exists(select 1 from loxada_hq.merch_exposure_release a join loxada_hq.merch_termination_request r on r.id=a.request_id and r.outcome='terminated' join loxada_hq.authority_hold h on h.id=a.hold_id join loxada_hq.procurement_intent old on old.id=h.intent_id where a.request_id=predecessor and old.source_namespace=p_peer and old.supplier_key=sup and old.sku_key=sku) then
  if exists(select 1 from loxada_hq.merch_termination_request t join loxada_hq.authority_hold h on h.id=t.hold_id join loxada_hq.procurement_intent old on old.id=h.intent_id where t.id=predecessor and t.decision='approved' and t.outcome is null and old.source_namespace=p_peer and old.supplier_key=sup and old.sku_key=sku) then return jsonb_build_object('status','staged','intent_id',source_id,'dependency','termination_reconciliation');end if;
  raise exception 'replacement requires reconciled original termination and same supplier/SKU';
 end if;
 insert into loxada_hq.procurement_intent(source_namespace,source_intent_id,source_version,supplier_key,sku_key,quantity,unit_cost_minor,currency,evidence_hash,routine_scope_hash,quote_valid_until,advance_minor,credit_limit_minor,credit_terms_hash,fixed_fee_minor,recover_unused_advance,predecessor_termination_id) values(p_peer,source_id,ver,sup,sku,qty,cost,'PHP',p->>'evidence_hash',scope_hash,valid_until,advance_amount,credit_cap,credit_hash,fixed_fee,recover_unused,predecessor) on conflict(source_namespace,source_intent_id,source_version) do nothing returning id into rid;
 if rid is null then
  select * into strict i from loxada_hq.procurement_intent where source_namespace=p_peer and source_intent_id=source_id and source_version=ver;
  if (i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.currency,i.evidence_hash,i.routine_scope_hash,i.quote_valid_until,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance,i.predecessor_termination_id) is distinct from (sup,sku,qty,cost,'PHP'::text,p->>'evidence_hash',scope_hash,valid_until,advance_amount,credit_cap,credit_hash,fixed_fee,recover_unused,predecessor) then raise exception 'intent conflict';end if;
  rid:=i.id;
 end if;
 perform loxada_hq.try_standing_procurement(rid);
 return jsonb_build_object('status','accepted','intent_id',source_id,'hq_intent_id',rid);
end $function$;
CREATE OR REPLACE FUNCTION loxada_hq.manage_standing_procurement(p_actor uuid, p_action text, p_data jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare sp loxada_hq.procurement_standing_policy;b loxada_hq.budget;i loxada_hq.procurement_intent;k uuid;ev text;expiry timestamptz;
begin
 perform 1 from loxada_hq.account where id=p_actor and active and role='executive' for update;
 if not found then raise exception 'executive required' using errcode='42501';end if;
 k:=(p_data->>'key')::uuid;ev:=trim(p_data->>'evidence');
 if coalesce(length(ev),0) not between 1 and 2000 then raise exception 'review evidence required';end if;
 if p_action='approve_standing' then
 expiry:=(p_data->>'expires_at')::timestamptz;
 select * into strict b from loxada_hq.budget where id=(p_data->>'budget_id')::uuid for update;
 select * into strict i from loxada_hq.procurement_intent where id=(p_data->>'id')::uuid and evidence_hash=p_data->>'evidence_hash' and source_version=(p_data->>'version')::integer;
 if i.predecessor_termination_id is not null or k is null or i.routine_scope_hash is null or b.department<>'merchandise' or b.currency<>i.currency or expiry is null or expiry<=clock_timestamp() or expiry>b.valid_to or b.valid_from>clock_timestamp() or i.amount_minor>b.limit_minor then raise exception 'invalid standing scope or validity';end if;
 select * into sp from loxada_hq.procurement_standing_policy where id=k;
 if found then if (sp.budget_id,sp.template_intent_id,sp.scope_hash,sp.evidence,sp.approved_by,sp.valid_until) is distinct from (b.id,i.id,i.routine_scope_hash,ev,p_actor,expiry) then raise exception 'standing authority replay conflict';end if;return k;end if;
 perform pg_advisory_xact_lock(hashtextextended(i.routine_scope_hash,0));
 if exists(select 1 from loxada_hq.procurement_standing_policy where scope_hash=i.routine_scope_hash and revoked_at is null and valid_until>clock_timestamp()) then raise exception 'existing current standing policy';end if;
 insert into loxada_hq.procurement_standing_policy(id,budget_id,template_intent_id,scope_hash,evidence,approved_by,valid_until) values(k,b.id,i.id,i.routine_scope_hash,ev,p_actor,expiry);
 perform loxada_hq.try_standing_procurement(i.id);
 return k;
 elsif p_action='revoke_standing' then
 select * into strict sp from loxada_hq.procurement_standing_policy where id=(p_data->>'id')::uuid;
 perform 1 from loxada_hq.budget where id=sp.budget_id for update;
 select * into strict sp from loxada_hq.procurement_standing_policy where id=sp.id for update;
 if sp.revoked_at is not null then if (sp.revoked_by,sp.revocation_reason) is distinct from (p_actor,ev) then raise exception 'revocation conflict';end if;return sp.id;end if;
 update loxada_hq.procurement_standing_policy set revoked_at=clock_timestamp(),revoked_by=p_actor,revocation_reason=ev where id=sp.id;return sp.id;
 else raise exception 'invalid standing policy action';end if;
end$function$;