-- P10/I05: approved exact recurring scope, central atomic exposure holds; no cached balance.
alter table loxada_hq.procurement_intent add column routine_scope_hash text check(routine_scope_hash ~ '^[0-9a-f]{64}$'),add column quote_valid_until timestamptz,add check((routine_scope_hash is null)=(quote_valid_until is null));
create table loxada_hq.procurement_standing_policy(
 id uuid primary key,budget_id uuid not null references loxada_hq.budget(id),
 template_intent_id uuid not null references loxada_hq.procurement_intent(id),
 scope_hash text not null check(scope_hash ~ '^[0-9a-f]{64}$'),
 evidence text not null check(length(trim(evidence)) between 1 and 2000),
 approved_by uuid not null references loxada_hq.account(id),approved_at timestamptz not null default clock_timestamp(),
 valid_until timestamptz not null,revoked_at timestamptz,revoked_by uuid references loxada_hq.account(id),revocation_reason text,
 check(valid_until>approved_at),check((revoked_at is null)=(revoked_by is null)));
alter table loxada_hq.procurement_standing_policy enable row level security;
revoke all on loxada_hq.procurement_standing_policy from public,anon,authenticated,service_role;
alter table loxada_hq.authority_hold add column standing_policy_id uuid references loxada_hq.procurement_standing_policy(id);
create index procurement_standing_scope on loxada_hq.procurement_standing_policy(scope_hash,valid_until) where revoked_at is null;
create function loxada_hq.try_standing_procurement(p_intent uuid) returns uuid language plpgsql set search_path=pg_catalog as $$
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
 if sp.revoked_at is not null or sp.valid_until<=clock_timestamp() or sp.scope_hash is distinct from i.routine_scope_hash or b.department<>'merchandise' or b.currency<>i.currency or b.valid_from>clock_timestamp() or expiry<=clock_timestamp() or not exists(select 1 from loxada_hq.procurement_intent t where t.id=sp.template_intent_id and (t.supplier_key,t.sku_key,t.quantity,t.unit_cost_minor,t.routine_scope_hash)=(i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.routine_scope_hash)) then return null;end if;
 select coalesce(sum(amount_minor),0) into occupied from loxada_hq.authority_hold where budget_id=b.id and state in('reserved','bound');
 if occupied+i.amount_minor>b.limit_minor then return null;end if;
 h:=loxada_hq.reserve_procurement(sp.approved_by,b.id,i.id,'standing:'||sp.id||':'||i.id,expiry);
 update loxada_hq.authority_hold set standing_policy_id=sp.id where id=h;
 return h;
end$$;
revoke all on function loxada_hq.try_standing_procurement(uuid) from public,anon,authenticated,service_role;
create function loxada_hq.manage_standing_procurement(p_actor uuid,p_action text,p_data jsonb) returns uuid language plpgsql set search_path=pg_catalog as $$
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
 if k is null or i.routine_scope_hash is null or b.department<>'merchandise' or b.currency<>i.currency or expiry is null or expiry<=clock_timestamp() or expiry>b.valid_to or b.valid_from>clock_timestamp() or i.amount_minor>b.limit_minor then raise exception 'invalid standing scope or validity';end if;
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
end$$;
revoke all on function loxada_hq.manage_standing_procurement(uuid,text,jsonb) from public,anon,authenticated,service_role;
CREATE OR REPLACE FUNCTION loxada_link.receive_intent(p_peer text, p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare i loxada_hq.procurement_intent%rowtype; rid uuid; qty bigint; cost bigint; ver integer; sup uuid; sku uuid; source_id uuid; k text;scope_hash text;valid_until timestamptz;
begin
 if p_peer<>'merch-v3-classroom' or (select count(*) from jsonb_object_keys(p)) not in (8,10) or not(p ?& array['intent_id','version','supplier_id','sku_id','quantity','unit_cost_minor','currency','evidence_hash']) or p->>'currency' is distinct from 'PHP' or coalesce(p->>'evidence_hash','')!~'^[0-9a-f]{64}$' then raise exception 'bad intent';end if;
 if p ? 'routine_scope_hash' or p ? 'quote_valid_until' then
 if (select count(*) from jsonb_object_keys(p))<>10 or not(p ?& array['routine_scope_hash','quote_valid_until']) or coalesce(p->>'routine_scope_hash','')!~'^[0-9a-f]{64}$' or p->>'quote_valid_until' is null then raise exception 'invalid recurring scope';end if;
 scope_hash:=p->>'routine_scope_hash';valid_until:=(p->>'quote_valid_until')::timestamptz;
 elsif (select count(*) from jsonb_object_keys(p))<>8 then raise exception 'unknown intent field';end if;
 foreach k in array array['quantity','unit_cost_minor'] loop if jsonb_typeof(p->k) is distinct from 'string' or coalesce(p->>k,'')!~'^[1-9][0-9]{0,18}$' then raise exception 'bad amount';end if;end loop;
 source_id:=(p->>'intent_id')::uuid;ver:=(p->>'version')::integer;sup:=(p->>'supplier_id')::uuid;sku:=(p->>'sku_id')::uuid;qty:=(p->>'quantity')::bigint;cost:=(p->>'unit_cost_minor')::bigint;
 insert into loxada_hq.procurement_intent(source_namespace,source_intent_id,source_version,supplier_key,sku_key,quantity,unit_cost_minor,currency,evidence_hash,routine_scope_hash,quote_valid_until) values(p_peer,source_id,ver,sup,sku,qty,cost,'PHP',p->>'evidence_hash',scope_hash,valid_until) on conflict(source_namespace,source_intent_id,source_version) do nothing returning id into rid;
 if rid is null then
  select * into strict i from loxada_hq.procurement_intent where source_namespace=p_peer and source_intent_id=source_id and source_version=ver;
  if (i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.currency,i.evidence_hash,i.routine_scope_hash,i.quote_valid_until) is distinct from (sup,sku,qty,cost,'PHP'::text,p->>'evidence_hash',scope_hash,valid_until) then raise exception 'intent conflict';end if;
  rid:=i.id;
 end if;
 perform loxada_hq.try_standing_procurement(rid);
 return jsonb_build_object('status','accepted','intent_id',source_id,'hq_intent_id',rid);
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
 if p_action in('approve_standing','revoke_standing') then return loxada_hq.manage_standing_procurement(actor,p_action,p_data);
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
 'budgets',coalesce((select jsonb_agg(to_jsonb(x) order by x.valid_from desc,x.id) from (select b.id,b.label,b.limit_minor,b.valid_from,b.valid_to,e.reserved_minor,e.bound_minor,e.available_minor from loxada_hq.budget b join loxada_hq.budget_exposure e on e.id=b.id where b.department='merchandise' order by b.valid_from desc limit 100) x),'[]'),
 'standing_policies',coalesce((select jsonb_agg(to_jsonb(s) order by s.approved_at desc) from (select sp.id,sp.budget_id,sp.template_intent_id,sp.evidence,sp.valid_until,sp.revoked_at,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor from loxada_hq.procurement_standing_policy sp join loxada_hq.procurement_intent i on i.id=sp.template_intent_id order by sp.approved_at desc limit 100)s),'[]'),
 'requests',coalesce((select jsonb_agg(to_jsonb(x) order by x.created_at desc,x.id) from (select i.id,i.source_intent_id,i.source_version,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.amount_minor,i.currency,i.evidence_hash,i.routine_scope_hash,i.quote_valid_until,i.created_at,h.standing_policy_id,h.id hold_id,h.state,h.expires_at,t.disposition,t.received_at from loxada_hq.procurement_intent i left join loxada_hq.authority_hold h on h.intent_id=i.id left join loxada_hq.terminal_receipt t on t.hold_id=h.id where i.source_namespace='merch-v3-classroom' order by i.created_at desc limit 100) x),'[]'));
end$function$;;
