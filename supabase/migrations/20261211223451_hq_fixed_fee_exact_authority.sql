-- P06/FR-13/FR-21/I04/I14: explicitly agreed fixed total allocated by accepted quantity, not an invented unit price.
alter table loxada_hq.procurement_intent add column fixed_fee_minor bigint;
alter table loxada_hq.procurement_intent alter column unit_cost_minor drop not null;
alter table loxada_hq.procurement_intent alter column amount_minor set expression as (coalesce(fixed_fee_minor,quantity*unit_cost_minor));
alter table loxada_hq.procurement_intent add constraint procurement_exact_compensation check((fixed_fee_minor is null and unit_cost_minor is not null and unit_cost_minor>0) or (fixed_fee_minor between 1 and 999999999999999 and unit_cost_minor is null));
CREATE OR REPLACE FUNCTION loxada_link.receive_intent(p_peer text, p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare i loxada_hq.procurement_intent%rowtype; rid uuid; qty bigint; cost bigint; ver integer; sup uuid; sku uuid; source_id uuid; k text;scope_hash text;valid_until timestamptz;advance_amount bigint:=0;credit_cap bigint:=0;credit_hash text;fixed_fee bigint;
begin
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
 insert into loxada_hq.procurement_intent(source_namespace,source_intent_id,source_version,supplier_key,sku_key,quantity,unit_cost_minor,currency,evidence_hash,routine_scope_hash,quote_valid_until,advance_minor,credit_limit_minor,credit_terms_hash,fixed_fee_minor) values(p_peer,source_id,ver,sup,sku,qty,cost,'PHP',p->>'evidence_hash',scope_hash,valid_until,advance_amount,credit_cap,credit_hash,fixed_fee) on conflict(source_namespace,source_intent_id,source_version) do nothing returning id into rid;
 if rid is null then
  select * into strict i from loxada_hq.procurement_intent where source_namespace=p_peer and source_intent_id=source_id and source_version=ver;
  if (i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.currency,i.evidence_hash,i.routine_scope_hash,i.quote_valid_until,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor) is distinct from (sup,sku,qty,cost,'PHP'::text,p->>'evidence_hash',scope_hash,valid_until,advance_amount,credit_cap,credit_hash,fixed_fee) then raise exception 'intent conflict';end if;
  rid:=i.id;
 end if;
 perform loxada_hq.try_standing_procurement(rid);
 return jsonb_build_object('status','accepted','intent_id',source_id,'hq_intent_id',rid);
end $function$;
CREATE OR REPLACE FUNCTION loxada_link.queue_grant(p_hold uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare h loxada_hq.authority_hold%rowtype;i loxada_hq.procurement_intent%rowtype;
begin
 select * into strict h from loxada_hq.authority_hold where id=p_hold for share;
 select * into strict i from loxada_hq.procurement_intent where id=h.intent_id;
 if h.state<>'reserved' or h.amount_minor<>i.amount_minor or i.source_namespace<>'merch-v3-classroom' then raise exception 'grant unavailable';end if;
 return loxada_link.enqueue(i.source_namespace,'authority.grant',h.id::text,jsonb_build_object('hold_id',h.id,'intent_id',i.source_intent_id,'version',i.source_version,'supplier_id',i.supplier_key,'sku_id',i.sku_key,'quantity',i.quantity::text,'unit_cost_minor',i.unit_cost_minor::text,'amount_minor',h.amount_minor::text,'currency',i.currency,'evidence_hash',i.evidence_hash,'granted_at',h.granted_at,'expires_at',h.expires_at)||case when i.fixed_fee_minor is not null then jsonb_build_object('fixed_fee_minor',i.fixed_fee_minor::text) else '{}'::jsonb end);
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
 if sp.revoked_at is not null or sp.valid_until<=clock_timestamp() or sp.scope_hash is distinct from i.routine_scope_hash or b.department<>'merchandise' or b.currency<>i.currency or b.valid_from>clock_timestamp() or expiry<=clock_timestamp() or not exists(select 1 from loxada_hq.procurement_intent t where t.id=sp.template_intent_id and (t.supplier_key,t.sku_key,t.quantity,t.unit_cost_minor,t.routine_scope_hash,t.advance_minor,t.credit_limit_minor,t.credit_terms_hash,t.fixed_fee_minor) is not distinct from (i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.routine_scope_hash,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor)) then return null;end if;
 select coalesce(sum(amount_minor),0) into occupied from loxada_hq.authority_hold where budget_id=b.id and state in('reserved','bound');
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
 'budgets',coalesce((select jsonb_agg(to_jsonb(x) order by x.valid_from desc,x.id) from (select b.id,b.label,b.limit_minor,b.valid_from,b.valid_to,e.reserved_minor,e.bound_minor,e.available_minor from loxada_hq.budget b join loxada_hq.budget_exposure e on e.id=b.id where b.department='merchandise' order by b.valid_from desc limit 100) x),'[]'),
 'standing_policies',coalesce((select jsonb_agg(to_jsonb(s) order by s.approved_at desc) from (select sp.id,sp.budget_id,sp.template_intent_id,sp.evidence,sp.valid_until,sp.revoked_at,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor from loxada_hq.procurement_standing_policy sp join loxada_hq.procurement_intent i on i.id=sp.template_intent_id order by sp.approved_at desc limit 100)s),'[]'),
 'requests',coalesce((select jsonb_agg(to_jsonb(x) order by x.created_at desc,x.id) from (select i.id,i.source_intent_id,i.source_version,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.amount_minor,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.currency,i.evidence_hash,i.routine_scope_hash,i.quote_valid_until,i.created_at,h.standing_policy_id,h.id hold_id,h.state,h.expires_at,t.disposition,t.received_at from loxada_hq.procurement_intent i left join loxada_hq.authority_hold h on h.intent_id=i.id left join loxada_hq.terminal_receipt t on t.hold_id=h.id where i.source_namespace='merch-v3-classroom' order by i.created_at desc limit 100) x),'[]'));
end$function$;