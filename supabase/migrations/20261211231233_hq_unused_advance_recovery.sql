-- P06/P10/FR21: explicit contract term for returning the unused confirmed advance after full accepted scope.
alter table loxada_hq.procurement_intent add column recover_unused_advance boolean not null default false,add check(not recover_unused_advance or advance_minor>0);
create table loxada_dw.fact_supplier_advance_recovery(
 inbox_id bigint primary key references loxada_dw.inbox(id),source_id bigint not null references loxada_dw.source_registry(source_id),recovery_key text not null,advance_inbox_id bigint not null unique references loxada_dw.fact_supplier_advance(inbox_id),supplier_sk bigint not null references loxada_dw.dim_supplier(supplier_sk),day date not null references loxada_dw.dim_date(day),amount_minor bigint not null check(amount_minor>0),currency text not null check(currency='PHP'),provider_effect_key text not null,unique(source_id,recovery_key),unique(source_id,provider_effect_key));
alter table loxada_dw.fact_supplier_advance_recovery enable row level security;
revoke all on loxada_dw.fact_supplier_advance_recovery from public,anon,authenticated,service_role;
CREATE OR REPLACE FUNCTION loxada_link.receive_intent(p_peer text, p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare i loxada_hq.procurement_intent%rowtype; rid uuid; qty bigint; cost bigint; ver integer; sup uuid; sku uuid; source_id uuid; k text;scope_hash text;valid_until timestamptz;advance_amount bigint:=0;credit_cap bigint:=0;credit_hash text;fixed_fee bigint;recover_unused boolean:=false;
begin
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
 insert into loxada_hq.procurement_intent(source_namespace,source_intent_id,source_version,supplier_key,sku_key,quantity,unit_cost_minor,currency,evidence_hash,routine_scope_hash,quote_valid_until,advance_minor,credit_limit_minor,credit_terms_hash,fixed_fee_minor,recover_unused_advance) values(p_peer,source_id,ver,sup,sku,qty,cost,'PHP',p->>'evidence_hash',scope_hash,valid_until,advance_amount,credit_cap,credit_hash,fixed_fee,recover_unused) on conflict(source_namespace,source_intent_id,source_version) do nothing returning id into rid;
 if rid is null then
  select * into strict i from loxada_hq.procurement_intent where source_namespace=p_peer and source_intent_id=source_id and source_version=ver;
  if (i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.currency,i.evidence_hash,i.routine_scope_hash,i.quote_valid_until,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance) is distinct from (sup,sku,qty,cost,'PHP'::text,p->>'evidence_hash',scope_hash,valid_until,advance_amount,credit_cap,credit_hash,fixed_fee,recover_unused) then raise exception 'intent conflict';end if;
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
 return loxada_link.enqueue(i.source_namespace,'authority.grant',h.id::text,jsonb_build_object('hold_id',h.id,'intent_id',i.source_intent_id,'version',i.source_version,'supplier_id',i.supplier_key,'sku_id',i.sku_key,'quantity',i.quantity::text,'unit_cost_minor',i.unit_cost_minor::text,'amount_minor',h.amount_minor::text,'currency',i.currency,'evidence_hash',i.evidence_hash,'granted_at',h.granted_at,'expires_at',h.expires_at)||case when i.fixed_fee_minor is not null then jsonb_build_object('fixed_fee_minor',i.fixed_fee_minor::text) else '{}'::jsonb end||case when i.credit_limit_minor>0 then jsonb_build_object('credit_limit_minor',i.credit_limit_minor::text,'credit_terms_hash',i.credit_terms_hash) else '{}'::jsonb end||case when i.recover_unused_advance then jsonb_build_object('recover_unused_advance',true) else '{}'::jsonb end);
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
 'standing_policies',coalesce((select jsonb_agg(to_jsonb(s) order by s.approved_at desc) from (select sp.id,sp.budget_id,sp.template_intent_id,sp.evidence,sp.valid_until,sp.revoked_at,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance from loxada_hq.procurement_standing_policy sp join loxada_hq.procurement_intent i on i.id=sp.template_intent_id order by sp.approved_at desc limit 100)s),'[]'),
 'requests',coalesce((select jsonb_agg(to_jsonb(x) order by x.created_at desc,x.id) from (select i.id,i.source_intent_id,i.source_version,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.amount_minor,i.advance_minor,i.credit_limit_minor,i.credit_terms_hash,i.fixed_fee_minor,i.recover_unused_advance,i.currency,i.evidence_hash,i.routine_scope_hash,i.quote_valid_until,i.created_at,h.standing_policy_id,h.id hold_id,h.state,h.expires_at,t.disposition,t.received_at from loxada_hq.procurement_intent i left join loxada_hq.authority_hold h on h.intent_id=i.id left join loxada_hq.terminal_receipt t on t.hold_id=h.id where i.source_namespace='merch-v3-classroom' order by i.created_at desc limit 100) x),'[]'));
end$function$;
CREATE OR REPLACE FUNCTION loxada_link.receive_merch_manifest(p_peer text, p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare sid bigint;bid uuid;batch loxada_dw.source_batch;member jsonb;hash text;missing_count integer;conflicts integer;expected_count integer;
begin
 if p_peer<>'merch-v3-classroom' or jsonb_typeof(p) is distinct from 'object' or (select count(*) from jsonb_object_keys(p))<>3 or not(p ?& array['batch_id','members','captured_at']) or jsonb_typeof(p->'members') is distinct from 'array' then raise exception 'invalid manifest';end if;
 bid:=(p->>'batch_id')::uuid;
 if bid is null or (p->>'captured_at')::timestamptz is null or (p->>'captured_at')::timestamptz>clock_timestamp()+interval '15 seconds' then raise exception 'invalid batch identity/time';end if;
 expected_count:=jsonb_array_length(p->'members');if expected_count not between 1 and 50 then raise exception 'invalid batch size';end if;
 select source_id into strict sid from loxada_dw.source_registry where namespace=p_peer and enabled and environment='classroom';
 hash:=encode(sha256(convert_to(p::text,'UTF8')),'hex');
 insert into loxada_dw.source_batch(source_id,batch_id,manifest,fingerprint) values(sid,bid,p,hash) on conflict do nothing;
 select * into strict batch from loxada_dw.source_batch where source_id=sid and batch_id=bid for update;
 if batch.manifest is distinct from p then raise exception 'manifest replay conflict';end if;
 if batch.reconciled_at is not null then return jsonb_build_object('status','accepted','batch_id',bid,'fingerprint',hash,'count',expected_count);end if;
 for member in select value from jsonb_array_elements(p->'members') loop
  if jsonb_typeof(member) is distinct from 'object' or (select count(*) from jsonb_object_keys(member))<>3 or not(member ?& array['event_id','event_type','payload_hash']) or coalesce(member->>'payload_hash','') !~ '^[a-f0-9]{64}$' or coalesce(member->>'event_type','') not in ('order.line.accepted','sale.line.fulfilled','money.verified','stock.movement.recorded','supplier.payable.recognized','supplier.settlement.confirmed','supplier.advance.confirmed','supplier.advance.recovered','supplier.balance.closed','customer.refund.confirmed','sale.cost.recorded','shipping.refund.confirmed','sale.adjustment.recorded','shipment.line.shortfall_resolved') then raise exception 'invalid member';end if;
  insert into loxada_dw.source_batch_member(source_id,batch_id,event_id,event_type,payload_hash) values(sid,bid,(member->>'event_id')::uuid,member->>'event_type',member->>'payload_hash') on conflict(source_id,batch_id,event_id) do nothing;
 end loop;
 if (select count(*) from loxada_dw.source_batch_member where source_id=sid and batch_id=bid)<>expected_count then raise exception 'duplicate member';end if;
 select count(*) filter(where i.id is null or i.applied_at is null),count(*) filter(where i.id is not null and (i.event_type<>m.event_type or encode(sha256(convert_to((i.envelope->'payload')::text,'UTF8')),'hex')<>m.payload_hash)) into missing_count,conflicts
 from loxada_dw.source_batch_member m left join loxada_dw.inbox i on i.source_id=m.source_id and i.event_id=m.event_id::text where m.source_id=sid and m.batch_id=bid;
 if conflicts>0 then return jsonb_build_object('status','rejected','batch_id',bid,'fingerprint',hash,'count',expected_count);end if;
 if missing_count>0 then return jsonb_build_object('status','staged','batch_id',bid,'fingerprint',hash,'count',expected_count,'missing',missing_count);end if;
 update loxada_dw.source_batch set reconciled_at=clock_timestamp() where source_id=sid and batch_id=bid;
 return jsonb_build_object('status','accepted','batch_id',bid,'fingerprint',hash,'count',expected_count);
end$function$;
CREATE OR REPLACE FUNCTION loxada_dw.stage_event(p_source bigint, p_event jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'loxada_dw'
AS $function$
declare s loxada_dw.source_registry%rowtype; e loxada_dw.inbox%rowtype; result bigint; p jsonb; keys text[]; expected text[]; k text;
begin
 select * into strict s from loxada_dw.source_registry where source_id=p_source and enabled for share;
 if jsonb_typeof(p_event) is distinct from 'object' then raise exception 'invalid envelope'; end if;
 select array_agg(x order by x) into keys from jsonb_object_keys(p_event) x;
 expected:=array['contract_version','department','effect_key','entity_id','entity_type','entity_version','environment','event_id','event_type','occurred_at','payload','recorded_at','schema_version','source_namespace'];
 if keys is distinct from expected or p_event->'contract_version' is distinct from '1'::jsonb or p_event->'schema_version' is distinct from '1'::jsonb or p_event->'entity_version' is distinct from '1'::jsonb then raise exception 'unsupported envelope'; end if;
 if (p_event->>'source_namespace',p_event->>'environment',p_event->>'department') is distinct from (s.namespace,s.environment,s.department) then raise exception 'source mismatch'; end if;
 foreach k in array array['event_id','entity_id','effect_key'] loop
  if jsonb_typeof(p_event->k) is distinct from 'string' or coalesce(p_event->>k,'') !~ '^[A-Za-z0-9][A-Za-z0-9._:-]{0,127}$' then raise exception 'invalid event identity'; end if;
 end loop;
 foreach k in array array['occurred_at','recorded_at'] loop
  if jsonb_typeof(p_event->k) is distinct from 'string' or coalesce(p_event->>k,'') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{3}Z$' then raise exception 'invalid UTC event time'; end if;
  if to_char((p_event->>k)::timestamptz at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') <> p_event->>k then raise exception 'invalid date'; end if;
 end loop;
 if (p_event->>'occurred_at')::timestamptz>(p_event->>'recorded_at')::timestamptz then raise exception 'invalid time order'; end if;
 p:=p_event->'payload';
 if jsonb_typeof(p) is distinct from 'object' then raise exception 'invalid payload'; end if;
 select array_agg(x order by x) into keys from jsonb_object_keys(p) x;
 case p_event->>'event_type'
 when 'order.line.accepted' then
  expected:=array['currency','customer_key','net_minor','offer_version_id','order_id','quantity','sku_id','unit'];
  if p_event->>'entity_type' is distinct from 'order_line' then raise exception 'wrong entity'; end if;
 when 'sale.line.fulfilled' then
  expected:=array['currency','net_minor','order_line_id','quantity','shipment_line_id','unit'];
  if p_event->>'entity_type' is distinct from 'fulfillment_line' or p->>'shipment_line_id' is distinct from p_event->>'entity_id' then raise exception 'wrong entity'; end if;
 when 'money.verified' then
  expected:=array['currency','kind','provider_account_key','provider_effect_id','signed_minor'];
  if p_event->>'entity_type' is distinct from 'money_event' or p->>'kind' is distinct from 'charge' then raise exception 'unsupported money event'; end if;
 when 'stock.movement.recorded' then
  expected:=array['currency','movement_kind','quantity','sku_id','source_record_key','unit'];
  if p_event->>'entity_type' is distinct from 'stock_movement' or coalesce(p->>'movement_kind','') not in ('receipt','dispatch','return','count_loss','replacement_dispatch','recovery') then raise exception 'invalid stock movement';end if;
 when 'supplier.payable.recognized' then
  expected:=case when p ? 'fixed_fee_minor' then array['accepted_before','accepted_quantity','amount_minor','commitment_key','currency','due_on','fixed_fee_minor','receipt_key','supplier_key'] else array['amount_minor','commitment_key','currency','due_on','receipt_key','supplier_key'] end;
  if p_event->>'entity_type' is distinct from 'supplier_payable' then raise exception 'wrong payable entity';end if;
 when 'supplier.settlement.confirmed' then
  expected:=array['amount_minor','currency','payable_key','provider_effect_key','supplier_key'];
  if p_event->>'entity_type' is distinct from 'supplier_settlement' then raise exception 'wrong settlement entity';end if;
 when 'supplier.advance.confirmed' then
 expected:=array['amount_minor','commitment_key','currency','provider_effect_key','supplier_key'];
 if p_event->>'entity_type' is distinct from 'supplier_advance' then raise exception 'wrong advance entity';end if;
 when 'supplier.advance.recovered' then
 expected:=array['advance_key','amount_minor','commitment_key','currency','provider_effect_key','supplier_key'];
 if p_event->>'entity_type' is distinct from 'supplier_advance_recovery' then raise exception 'wrong recovery entity';end if;
 when 'supplier.balance.closed' then
 expected:=case when p ? 'credit_minor' then array['advance_key','advance_minor','cash_minor','credit_minor','credit_note_key','credit_terms_hash','currency','gross_minor','payable_key','provider_effect_key','supplier_key'] else array['advance_key','advance_minor','cash_minor','currency','gross_minor','payable_key','provider_effect_key','supplier_key'] end;
 if p_event->>'entity_type' is distinct from 'supplier_balance' then raise exception 'wrong balance entity';end if;
 when 'customer.refund.confirmed' then
 expected:=array['amount_minor','charge_key','currency','order_line_key','provider_effect_key'];
 if p_event->>'entity_type' is distinct from 'refund_operation' then raise exception 'invalid refund entity';end if;
 when 'sale.cost.recorded' then
 expected:=array['cost_kind','cost_minor','currency','fulfillment_line_id','quantity','stock_movement_id','unit'];
 if p_event->>'entity_type' is distinct from 'sale_cost' or p_event->>'entity_id' is distinct from p->>'stock_movement_id' or coalesce(p->>'cost_kind','') not in ('delivery','return') then raise exception 'invalid sale cost';end if;
 when 'shipping.refund.confirmed' then
 expected:=array['amount_minor','charge_key','currency','obligation_id','order_id','provider_effect_key'];
 if p_event->>'entity_type' is distinct from 'refund_operation' then raise exception 'invalid shipping refund entity';end if;
 when 'sale.adjustment.recorded' then
 expected:=array['currency','fulfillment_line_id','reduction_minor','refund_key'];
 if p_event->>'entity_type' is distinct from 'sale_adjustment' or p_event->>'entity_id' is distinct from p->>'refund_key' then raise exception 'invalid adjustment identity';end if;
 when 'shipment.line.shortfall_resolved' then
 expected:=array['currency','missing_cost_minor','missing_minor','missing_quantity','order_line_id','received_cost_minor','received_minor','received_quantity','refund_key','shipment_line_id','stock_movement_id','unit'];
 if p_event->>'entity_type' is distinct from 'shipment_line' or p_event->>'entity_id' is distinct from p->>'shipment_line_id' then raise exception 'invalid shortfall identity';end if;
 else raise exception 'unknown event type';
 end case;
 if keys is distinct from expected or p->>'currency' is distinct from 'PHP' then raise exception 'invalid payload scope'; end if;
 foreach k in array expected loop
  if jsonb_typeof(p->k) is distinct from 'string' then raise exception 'payload field must be string'; end if;
  if k='quantity' and p_event->>'event_type'='stock.movement.recorded' then
   if (p->>k) !~ '^-?[1-9][0-9]{0,18}$' or ((p->>k)::bigint>0) is distinct from (p->>'movement_kind' in ('receipt','return','recovery')) then raise exception 'invalid stock delta';end if;
  elsif k in ('quantity','net_minor','signed_minor','amount_minor','cost_minor','reduction_minor','missing_cost_minor','missing_minor','missing_quantity','received_cost_minor','received_minor','received_quantity','advance_minor','gross_minor','cash_minor','accepted_before','accepted_quantity','fixed_fee_minor','credit_minor') then
   if (p->>k) !~ '^(0|[1-9][0-9]{0,18})$' then raise exception 'invalid integer'; end if;
   if (p->>k)::bigint<0 or (k not in ('net_minor','cost_minor','reduction_minor','missing_cost_minor','missing_minor','missing_quantity','received_cost_minor','received_minor','received_quantity','cash_minor','accepted_before') and (p->>k)::bigint=0 and not(k='advance_minor' and p ? 'credit_minor')) then raise exception 'invalid amount or quantity'; end if;
  elsif k='credit_terms_hash' then if (p->>k) !~ '^[a-f0-9]{64}$' then raise exception 'invalid credit terms hash';end if;
  elsif k='due_on' then if (p->>k) !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' or ((p->>k)::date)::text<>p->>k then raise exception 'invalid due date';end if;
  elsif k='unit' then if p->>k<>'each' then raise exception 'invalid unit'; end if;
  elsif k not in ('currency','kind','movement_kind','cost_kind') and (p->>k) !~ '^[A-Za-z0-9][A-Za-z0-9._:-]{0,127}$' then raise exception 'invalid payload identity';
  end if;
 end loop;
 insert into loxada_dw.inbox(source_id,event_id,effect_key,event_type,envelope)
 values(p_source,p_event->>'event_id',p_event->>'effect_key',p_event->>'event_type',p_event)
 on conflict(source_id,event_id) do nothing returning id into result;
 if result is not null then return result; end if;
 select * into strict e from loxada_dw.inbox where source_id=p_source and event_id=p_event->>'event_id' for update;
 if e.envelope is distinct from p_event then raise exception 'conflicting event replay'; end if;
 return e.id;
end $function$;
CREATE OR REPLACE FUNCTION loxada_dw.apply_event(p_id bigint)
 RETURNS boolean
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'loxada_dw'
AS $function$
declare e loxada_dw.inbox%rowtype; p jsonb; d date; ck bigint; sk bigint; ok bigint; line loxada_dw.fact_order_line%rowtype; supplier_dim bigint; payable loxada_dw.fact_supplier_payable%rowtype; charge_row loxada_dw.fact_money%rowtype; amt bigint;fulfilled loxada_dw.fact_fulfilled_sale%rowtype;movement loxada_dw.fact_stock_movement%rowtype;initial_cost loxada_dw.fact_sale_cost%rowtype;refund_fact loxada_dw.fact_customer_refund%rowtype;rq bigint;mq bigint;rv bigint;mv bigint;rc bigint;mc bigint;adv loxada_dw.fact_supplier_advance;intent loxada_hq.procurement_intent;terminal_at timestamptz;offset_amount bigint;cash_amount bigint;fee_before bigint;fee_qty bigint;fee_total bigint;credit_amount bigint;recovered_minor bigint;
begin
 select * into strict e from loxada_dw.inbox where id=p_id for update;
 if e.applied_at is not null then return false; end if;
 p:=e.envelope->'payload';
 d:=((e.envelope->>'occurred_at')::timestamptz at time zone 'Asia/Manila')::date;
 insert into loxada_dw.dim_date values(d,extract(year from d),extract(quarter from d),extract(month from d)) on conflict(day) do nothing;
 case e.event_type
 when 'order.line.accepted' then
  insert into loxada_dw.dim_customer(source_id,customer_key) values(e.source_id,p->>'customer_key') on conflict do nothing;
  select customer_sk into strict ck from loxada_dw.dim_customer where source_id=e.source_id and customer_key=p->>'customer_key';
  insert into loxada_dw.dim_sku(source_id,sku_key) values(e.source_id,p->>'sku_id') on conflict do nothing;
  select sku_sk into strict sk from loxada_dw.dim_sku where source_id=e.source_id and sku_key=p->>'sku_id';
  insert into loxada_dw.dim_offer(source_id,offer_key,sku_sk) values(e.source_id,p->>'offer_version_id',sk) on conflict do nothing;
  select offer_sk into strict ok from loxada_dw.dim_offer where source_id=e.source_id and offer_key=p->>'offer_version_id' and sku_sk=sk;
  insert into loxada_dw.fact_order_line values(e.id,e.source_id,e.envelope->>'entity_id',p->>'order_id',d,ck,sk,ok,(p->>'quantity')::bigint,(p->>'net_minor')::bigint,'PHP');
 when 'sale.line.fulfilled' then
  select * into line from loxada_dw.fact_order_line where source_id=e.source_id and order_line_key=p->>'order_line_id' for update;
  if not found then raise exception 'order dependency not applied' using errcode='55000'; end if;
  if exists(select 1 from loxada_dw.fact_delivery_shortfall where order_line_inbox_id=line.inbox_id) then raise exception 'line already resolved by shortfall';end if;
  if (line.quantity,line.net_minor) is distinct from ((p->>'quantity')::bigint,(p->>'net_minor')::bigint) or d<line.day then raise exception 'fulfillment mismatch'; end if;
  insert into loxada_dw.fact_fulfilled_sale values(e.id,e.source_id,p->>'shipment_line_id',line.inbox_id,d,line.customer_sk,line.sku_sk,line.offer_sk,line.quantity,line.net_minor,'PHP');
 when 'money.verified' then
  insert into loxada_dw.fact_money values(e.id,e.source_id,e.envelope->>'entity_id',p->>'provider_account_key',p->>'provider_effect_id',d,p->>'kind',(p->>'signed_minor')::bigint,'PHP');
 when 'stock.movement.recorded' then
  insert into loxada_dw.dim_sku(source_id,sku_key) values(e.source_id,p->>'sku_id') on conflict do nothing;
  select sku_sk into strict sk from loxada_dw.dim_sku where source_id=e.source_id and sku_key=p->>'sku_id';
  insert into loxada_dw.fact_stock_movement(inbox_id,source_id,movement_key,sku_sk,day,movement_kind,quantity,source_record_key) values(e.id,e.source_id,e.envelope->>'entity_id',sk,d,p->>'movement_kind',(p->>'quantity')::bigint,p->>'source_record_key');
 when 'supplier.payable.recognized' then
  select i.* into intent from loxada_hq.procurement_intent i join loxada_hq.authority_hold h on h.intent_id=i.id and h.state='bound' join loxada_hq.terminal_receipt t on t.hold_id=h.id and t.disposition='bound' where i.source_namespace=e.envelope->>'source_namespace' and t.commitment_key::text=p->>'commitment_key' for update of i;
  if p ? 'fixed_fee_minor' then
   if not found then raise exception 'bound fixed fee commitment dependency not applied' using errcode='55000';end if;
   fee_before:=(p->>'accepted_before')::bigint;fee_qty:=(p->>'accepted_quantity')::bigint;fee_total:=(p->>'fixed_fee_minor')::bigint;
   if intent.fixed_fee_minor is distinct from fee_total or intent.supplier_key::text is distinct from p->>'supplier_key' or fee_before<0 or fee_qty<=0 or fee_before::numeric+fee_qty>intent.quantity or (floor(fee_total::numeric*(fee_before+fee_qty)/intent.quantity)-floor(fee_total::numeric*fee_before/intent.quantity)) is distinct from (p->>'amount_minor')::numeric then raise exception 'fixed fee allocation mismatch';end if;
   select m.* into movement from loxada_dw.fact_stock_movement m join loxada_dw.dim_sku s on s.sku_sk=m.sku_sk and s.source_id=m.source_id where m.source_id=e.source_id and m.movement_kind='receipt' and m.source_record_key=p->>'receipt_key' and s.sku_key=intent.sku_key::text;
   if not found then raise exception 'receipt dependency not applied' using errcode='55000';end if;
   if movement.quantity<>fee_qty or movement.day>d then raise exception 'fixed fee receipt scope mismatch';end if;
   if exists(select 1 from loxada_dw.fact_supplier_payable x where x.source_id=e.source_id and x.commitment_key=p->>'commitment_key' and (x.fixed_fee_minor is null or (x.accepted_before::numeric<fee_before::numeric+fee_qty and fee_before::numeric<x.accepted_before::numeric+x.accepted_quantity))) then raise exception 'overlapping fixed fee receipt allocation';end if;
  elsif intent.fixed_fee_minor is not null then raise exception 'fixed fee allocation evidence required';end if;
  insert into loxada_dw.dim_supplier(source_id,supplier_key) values(e.source_id,p->>'supplier_key') on conflict do nothing;
  select supplier_sk into strict supplier_dim from loxada_dw.dim_supplier where source_id=e.source_id and supplier_key=p->>'supplier_key';
  if (p->>'due_on')::date<d then raise exception 'due date precedes payable';end if;
  insert into loxada_dw.fact_supplier_payable(inbox_id,source_id,payable_key,supplier_sk,receipt_key,commitment_key,day,due_on,amount_minor,currency,accepted_before,accepted_quantity,fixed_fee_minor) values(e.id,e.source_id,e.envelope->>'entity_id',supplier_dim,p->>'receipt_key',p->>'commitment_key',d,(p->>'due_on')::date,(p->>'amount_minor')::bigint,'PHP',fee_before,fee_qty,fee_total);
 when 'supplier.settlement.confirmed' then
  select * into payable from loxada_dw.fact_supplier_payable where source_id=e.source_id and payable_key=p->>'payable_key' for update;
  if not found then raise exception 'payable dependency not applied' using errcode='55000';end if;
  select supplier_sk into strict supplier_dim from loxada_dw.dim_supplier where source_id=e.source_id and supplier_key=p->>'supplier_key';
  if exists(select 1 from loxada_hq.procurement_intent i join loxada_hq.authority_hold h on h.intent_id=i.id and h.state='bound' join loxada_hq.terminal_receipt t on t.hold_id=h.id where t.commitment_key::text=payable.commitment_key and i.source_namespace=e.envelope->>'source_namespace' and i.advance_minor>0) then
   select * into adv from loxada_dw.fact_supplier_advance where source_id=e.source_id and commitment_key=payable.commitment_key for update;
   if not found or adv.amount_minor>coalesce((select sum(b.advance_minor) from loxada_dw.fact_supplier_balance b where b.advance_inbox_id=adv.inbox_id),0) then raise exception 'advance allocation dependency not applied' using errcode='55000';end if;
  end if;
  if exists(select 1 from loxada_dw.fact_supplier_balance where payable_inbox_id=payable.inbox_id) then raise exception 'payable already closed by advance balance';end if;
  if payable.supplier_sk<>supplier_dim or payable.amount_minor<>(p->>'amount_minor')::bigint or d<payable.day then raise exception 'settlement mismatch';end if;
  insert into loxada_dw.fact_supplier_settlement(inbox_id,source_id,settlement_key,payable_inbox_id,supplier_sk,day,amount_minor,currency,provider_effect_key) values(e.id,e.source_id,e.envelope->>'entity_id',payable.inbox_id,supplier_dim,d,payable.amount_minor,'PHP',p->>'provider_effect_key');
 when 'supplier.advance.confirmed' then
  select i.* into intent from loxada_hq.procurement_intent i join loxada_hq.authority_hold h on h.intent_id=i.id and h.state='bound' join loxada_hq.terminal_receipt t on t.hold_id=h.id and t.disposition='bound' where i.source_namespace=e.envelope->>'source_namespace' and t.commitment_key::text=p->>'commitment_key';
  if not found then raise exception 'bound commitment dependency not applied' using errcode='55000';end if;
  select t.source_terminal_at into strict terminal_at from loxada_hq.authority_hold h join loxada_hq.terminal_receipt t on t.hold_id=h.id where h.intent_id=intent.id and t.commitment_key::text=p->>'commitment_key';
  if intent.supplier_key::text<>p->>'supplier_key' or intent.advance_minor<>(p->>'amount_minor')::bigint or (e.envelope->>'occurred_at')::timestamptz<terminal_at then raise exception 'advance exceeds authorized contract scope';end if;
  insert into loxada_dw.dim_supplier(source_id,supplier_key) values(e.source_id,p->>'supplier_key') on conflict do nothing;
  select supplier_sk into strict supplier_dim from loxada_dw.dim_supplier where source_id=e.source_id and supplier_key=p->>'supplier_key';
  insert into loxada_dw.fact_supplier_advance(inbox_id,source_id,advance_key,commitment_key,supplier_sk,day,amount_minor,currency,provider_effect_key) values(e.id,e.source_id,e.envelope->>'entity_id',p->>'commitment_key',supplier_dim,d,intent.advance_minor,'PHP',p->>'provider_effect_key');
 when 'supplier.advance.recovered' then
  select * into adv from loxada_dw.fact_supplier_advance where source_id=e.source_id and advance_key=p->>'advance_key' for update;
  if not found then raise exception 'advance dependency not applied' using errcode='55000';end if;
  select i.* into intent from loxada_hq.procurement_intent i join loxada_hq.authority_hold h on h.intent_id=i.id and h.state='bound' join loxada_hq.terminal_receipt t on t.hold_id=h.id and t.disposition='bound' where i.source_namespace=e.envelope->>'source_namespace' and t.commitment_key::text=adv.commitment_key;
  if not found then raise exception 'bound recovery commitment dependency not applied' using errcode='55000';end if;
  select supplier_sk into strict supplier_dim from loxada_dw.dim_supplier where source_id=e.source_id and supplier_key=p->>'supplier_key';
  recovered_minor:=(p->>'amount_minor')::bigint;
  if not intent.recover_unused_advance or intent.advance_minor<>adv.amount_minor or adv.commitment_key is distinct from p->>'commitment_key' or adv.supplier_sk<>supplier_dim or intent.supplier_key::text is distinct from p->>'supplier_key' or d<adv.day or recovered_minor<=0 or recovered_minor>adv.amount_minor then raise exception 'recovery outside authorized advance scope';end if;
  if coalesce((select sum(x.amount_minor) from loxada_dw.fact_supplier_payable x where x.source_id=e.source_id and x.commitment_key=adv.commitment_key),0)<intent.amount_minor or exists(select 1 from loxada_dw.fact_supplier_payable x where x.source_id=e.source_id and x.commitment_key=adv.commitment_key and not exists(select 1 from loxada_dw.fact_supplier_settlement s where s.payable_inbox_id=x.inbox_id) and not exists(select 1 from loxada_dw.fact_supplier_balance b where b.payable_inbox_id=x.inbox_id)) then raise exception 'recovery payable dependencies not applied' using errcode='55000';end if;
  if coalesce((select sum(x.amount_minor) from loxada_dw.fact_supplier_payable x where x.source_id=e.source_id and x.commitment_key=adv.commitment_key),0)<>intent.amount_minor or recovered_minor+coalesce((select sum(b.advance_minor) from loxada_dw.fact_supplier_balance b where b.advance_inbox_id=adv.inbox_id),0)<>adv.amount_minor then raise exception 'advance recovery conservation mismatch';end if;
  insert into loxada_dw.fact_supplier_advance_recovery(inbox_id,source_id,recovery_key,advance_inbox_id,supplier_sk,day,amount_minor,currency,provider_effect_key) values(e.id,e.source_id,e.envelope->>'entity_id',adv.inbox_id,supplier_dim,d,recovered_minor,'PHP',p->>'provider_effect_key');
 when 'supplier.balance.closed' then
  select * into payable from loxada_dw.fact_supplier_payable where source_id=e.source_id and payable_key=p->>'payable_key' for update;
  if not found then raise exception 'payable dependency not applied' using errcode='55000';end if;
  select supplier_sk into strict supplier_dim from loxada_dw.dim_supplier where source_id=e.source_id and supplier_key=p->>'supplier_key';
  offset_amount:=(p->>'advance_minor')::bigint;cash_amount:=(p->>'cash_minor')::bigint;credit_amount:=coalesce((p->>'credit_minor')::bigint,0);
  if credit_amount>0 then
   select i.* into intent from loxada_hq.procurement_intent i join loxada_hq.authority_hold h on h.intent_id=i.id and h.state='bound' join loxada_hq.terminal_receipt t on t.hold_id=h.id and t.disposition='bound' where i.source_namespace=e.envelope->>'source_namespace' and t.commitment_key::text=payable.commitment_key for update of i;
   if not found then raise exception 'bound credit commitment dependency not applied' using errcode='55000';end if;
   if intent.supplier_key::text is distinct from p->>'supplier_key' or intent.credit_terms_hash is distinct from p->>'credit_terms_hash' or credit_amount+coalesce((select sum(b.credit_minor) from loxada_dw.fact_supplier_balance b join loxada_dw.fact_supplier_payable x on x.inbox_id=b.payable_inbox_id where x.source_id=e.source_id and x.commitment_key=payable.commitment_key),0)>intent.credit_limit_minor then raise exception 'credit scope exceeds authorized terms';end if;
  end if;
  if offset_amount>0 then
   select * into adv from loxada_dw.fact_supplier_advance where source_id=e.source_id and advance_key=p->>'advance_key' for update;
   if not found then raise exception 'advance dependency not applied' using errcode='55000';end if;
   if adv.supplier_sk<>supplier_dim or adv.commitment_key<>payable.commitment_key or d<adv.day or offset_amount+coalesce((select sum(b.advance_minor) from loxada_dw.fact_supplier_balance b where b.advance_inbox_id=adv.inbox_id),0)+coalesce((select sum(r.amount_minor) from loxada_dw.fact_supplier_advance_recovery r where r.advance_inbox_id=adv.inbox_id),0)>adv.amount_minor then raise exception 'advance allocation mismatch';end if;
  elsif credit_amount<=0 or p->>'advance_key' is distinct from 'none' then raise exception 'invalid noncash allocation';end if;
  if credit_amount>0 then
   if intent.advance_minor=0 and offset_amount>0 then raise exception 'unagreed advance allocation';end if;
   if intent.advance_minor>0 then
    if offset_amount=0 then select * into adv from loxada_dw.fact_supplier_advance where source_id=e.source_id and commitment_key=payable.commitment_key for update;end if;
    if adv.inbox_id is null then raise exception 'agreed advance dependency not applied' using errcode='55000';end if;
    if adv.amount_minor<>intent.advance_minor or adv.supplier_sk<>supplier_dim or d<adv.day then raise exception 'credit advance scope mismatch';end if;
    if cash_amount>0 and adv.amount_minor>offset_amount+coalesce((select sum(b.advance_minor) from loxada_dw.fact_supplier_balance b where b.advance_inbox_id=adv.inbox_id),0) then raise exception 'prior advance allocations not yet applied' using errcode='55000';end if;
   end if;
  end if;
  if payable.supplier_sk<>supplier_dim or payable.amount_minor<>(p->>'gross_minor')::bigint or offset_amount::numeric+cash_amount+credit_amount<>payable.amount_minor or d<payable.day or (cash_amount=0) is distinct from (p->>'provider_effect_key'='none') or exists(select 1 from loxada_dw.fact_supplier_settlement where payable_inbox_id=payable.inbox_id) then raise exception 'credit/advance/cash conservation mismatch';end if;
  insert into loxada_dw.fact_supplier_balance(inbox_id,source_id,balance_key,payable_inbox_id,advance_inbox_id,supplier_sk,day,gross_minor,advance_minor,cash_minor,currency,provider_effect_key,credit_minor,credit_note_key,credit_terms_hash) values(e.id,e.source_id,e.envelope->>'entity_id',payable.inbox_id,case when offset_amount>0 then adv.inbox_id end,supplier_dim,d,payable.amount_minor,offset_amount,cash_amount,'PHP',nullif(p->>'provider_effect_key','none'),credit_amount,p->>'credit_note_key',p->>'credit_terms_hash');
 when 'customer.refund.confirmed' then
 select * into charge_row from loxada_dw.fact_money where source_id=e.source_id and money_event_key=p->>'charge_key' and kind='charge' for update;
 if not found then raise exception 'charge dependency not applied' using errcode='55000';end if;
 select * into line from loxada_dw.fact_order_line where source_id=e.source_id and order_line_key=p->>'order_line_key' for update;
 if not found then raise exception 'order dependency not applied' using errcode='55000';end if;
 amt:=(p->>'amount_minor')::bigint;
 if d<charge_row.day or d<line.day or amt+coalesce((select -sum(signed_minor) from loxada_dw.fact_customer_refund where charge_inbox_id=charge_row.inbox_id),0)+coalesce((select -sum(signed_minor) from loxada_dw.fact_shipping_refund where charge_inbox_id=charge_row.inbox_id),0)>charge_row.signed_minor or amt+coalesce((select -sum(signed_minor) from loxada_dw.fact_customer_refund where line_inbox_id=line.inbox_id),0)>line.net_minor then raise exception 'refund cap or date invalid';end if;
 insert into loxada_dw.fact_customer_refund values(e.id,e.source_id,e.envelope->>'entity_id',charge_row.inbox_id,line.inbox_id,d,-amt,p->>'provider_effect_key');
 when 'sale.cost.recorded' then
 select * into fulfilled from loxada_dw.fact_fulfilled_sale where source_id=e.source_id and shipment_line_key=p->>'fulfillment_line_id' for update;
 if not found then raise exception 'fulfillment dependency not applied' using errcode='55000';end if;
 select * into movement from loxada_dw.fact_stock_movement where source_id=e.source_id and movement_key=p->>'stock_movement_id';
 if not found then raise exception 'stock movement dependency not applied' using errcode='55000';end if;
 amt:=(p->>'cost_minor')::bigint;
 if movement.sku_sk<>fulfilled.sku_sk or abs(movement.quantity)<>(p->>'quantity')::bigint then raise exception 'cost movement mismatch';end if;
 if p->>'cost_kind'='delivery' then
  if movement.movement_kind<>'dispatch' or d<>fulfilled.day or movement.day>d or abs(movement.quantity)<>fulfilled.quantity then raise exception 'delivery cost scope mismatch';end if;
 else
  select * into initial_cost from loxada_dw.fact_sale_cost where fulfillment_inbox_id=fulfilled.inbox_id and cost_kind='delivery';
  if not found then raise exception 'delivery cost dependency not applied' using errcode='55000';end if;
  if movement.movement_kind<>'return' or d<>movement.day or d<fulfilled.day or abs(movement.quantity)+coalesce((select sum(quantity) from loxada_dw.fact_sale_cost where fulfillment_inbox_id=fulfilled.inbox_id and cost_kind='return'),0)>initial_cost.quantity or amt+coalesce((select sum(cost_minor) from loxada_dw.fact_sale_cost where fulfillment_inbox_id=fulfilled.inbox_id and cost_kind='return'),0)>initial_cost.cost_minor then raise exception 'return cost cap/scope mismatch';end if;
 end if;
 insert into loxada_dw.fact_sale_cost values(e.id,e.source_id,fulfilled.inbox_id,movement.inbox_id,d,p->>'cost_kind',abs(movement.quantity),amt,'PHP');
 when 'shipping.refund.confirmed' then
 select * into charge_row from loxada_dw.fact_money where source_id=e.source_id and money_event_key=p->>'charge_key' and kind='charge' for update;
 if not found then raise exception 'charge dependency not applied' using errcode='55000';end if;
 if not exists(select 1 from loxada_dw.fact_order_line where source_id=e.source_id and order_key=p->>'order_id') then raise exception 'order dependency not applied' using errcode='55000';end if;
 amt:=(p->>'amount_minor')::bigint;
 if d<charge_row.day or amt+coalesce((select -sum(signed_minor) from loxada_dw.fact_customer_refund where charge_inbox_id=charge_row.inbox_id),0)+coalesce((select -sum(signed_minor) from loxada_dw.fact_shipping_refund where charge_inbox_id=charge_row.inbox_id),0)>charge_row.signed_minor then raise exception 'refund cap or date invalid';end if;
 insert into loxada_dw.fact_shipping_refund values(e.id,e.source_id,e.envelope->>'entity_id',charge_row.inbox_id,p->>'order_id',p->>'obligation_id',d,-amt,p->>'provider_effect_key');
 when 'sale.adjustment.recorded' then
 select * into refund_fact from loxada_dw.fact_customer_refund where source_id=e.source_id and refund_key=p->>'refund_key';
 if not found then raise exception 'refund dependency not applied' using errcode='55000';end if;
 select * into fulfilled from loxada_dw.fact_fulfilled_sale where source_id=e.source_id and shipment_line_key=p->>'fulfillment_line_id' for update;
 if not found then raise exception 'fulfillment dependency not applied' using errcode='55000';end if;
 amt:=(p->>'reduction_minor')::bigint;
 if refund_fact.line_inbox_id<>fulfilled.order_line_inbox_id or d<>greatest(refund_fact.day,fulfilled.day) or amt> -refund_fact.signed_minor or amt+coalesce((select sum(reduction_minor) from loxada_dw.fact_sale_adjustment where fulfillment_inbox_id=fulfilled.inbox_id),0)>fulfilled.net_minor then raise exception 'recognition adjustment scope or cap mismatch';end if;
 insert into loxada_dw.fact_sale_adjustment values(e.id,e.source_id,refund_fact.inbox_id,fulfilled.inbox_id,d,amt);
 when 'shipment.line.shortfall_resolved' then
 select * into line from loxada_dw.fact_order_line where source_id=e.source_id and order_line_key=p->>'order_line_id' for update;
 if not found then raise exception 'order dependency not applied' using errcode='55000';end if;
 select * into movement from loxada_dw.fact_stock_movement where source_id=e.source_id and movement_key=p->>'stock_movement_id';
 if not found then raise exception 'dispatch dependency not applied' using errcode='55000';end if;
 if exists(select 1 from loxada_dw.fact_fulfilled_sale where order_line_inbox_id=line.inbox_id) then raise exception 'line already fulfilled';end if;
 rq:=(p->>'received_quantity')::bigint;mq:=(p->>'missing_quantity')::bigint;rv:=(p->>'received_minor')::bigint;mv:=(p->>'missing_minor')::bigint;rc:=(p->>'received_cost_minor')::bigint;mc:=(p->>'missing_cost_minor')::bigint;
 if rq+mq<>line.quantity or rv+mv<>line.net_minor or rv<>floor(line.net_minor::numeric*rq/line.quantity) or rc<>floor((rc::numeric+mc)*rq/line.quantity) or movement.sku_sk<>line.sku_sk or movement.quantity<>-line.quantity or movement.movement_kind<>'dispatch' or movement.day>d or line.day>d then raise exception 'shortfall scope or allocation mismatch';end if;
 if mv>0 then
 select * into refund_fact from loxada_dw.fact_customer_refund where source_id=e.source_id and refund_key=p->>'refund_key';
 if not found then raise exception 'refund dependency not applied' using errcode='55000';end if;
 if refund_fact.line_inbox_id<>line.inbox_id or -refund_fact.signed_minor<>mv then raise exception 'shortfall refund mismatch';end if;
 elsif p->>'refund_key'<>'none' then raise exception 'unexpected refund reference';end if;
 insert into loxada_dw.fact_delivery_shortfall values(e.id,e.source_id,p->>'shipment_line_id',line.inbox_id,movement.inbox_id,refund_fact.inbox_id,d,rq,mq,rv,mv,rc,mc);
 if rq>0 then
 insert into loxada_dw.fact_fulfilled_sale values(e.id,e.source_id,p->>'shipment_line_id',line.inbox_id,d,line.customer_sk,line.sku_sk,line.offer_sk,rq,rv,'PHP');
 insert into loxada_dw.fact_sale_cost values(e.id,e.source_id,e.id,movement.inbox_id,d,'delivery',rq,rc,'PHP');
 end if;
 else raise exception 'unknown event';
 end case;
 update loxada_dw.inbox set applied_at=now() where id=e.id;
 return true;
end $function$;
CREATE OR REPLACE FUNCTION loxada_dw.query_supplier_finance(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare measure text:=p->>'measure';ar text:=coalesce(p->>'row','supplier');ac text:=coalesce(p->>'column','none');st date:=(p->>'start')::date;en date:=(p->>'end')::date;rank_mode text:=coalesce(p->>'rank','none');rn int:=coalesce((p->>'n')::int,10);sid bigint;rev loxada_dw.period_revision;cells jsonb;n int;sf text:=nullif(p->>'supplier','');
begin
 if jsonb_typeof(p) is distinct from 'object' or length(p::text)>4000 or exists(select 1 from jsonb_object_keys(p) k where k not in ('analysis','measure','row','column','start','end','sku','customer','supplier','rank','n','revision_id')) or coalesce(p->>'analysis','descriptive')<>'descriptive' or nullif(p->>'sku','') is not null or nullif(p->>'customer','') is not null or coalesce(length(sf),0)>128 or measure not in('supplier_payable_minor','supplier_settled_minor','supplier_advance_minor','supplier_advance_applied_minor','supplier_cash_paid_minor','supplier_credit_applied_minor','supplier_advance_recovered_minor','supplier_net_cash_paid_minor') or ar not in('none','day','month','quarter','year','supplier') or ac not in('none','day','month','quarter','year','supplier') or (ar=ac and ar<>'none') or st is null or en is null or en<st or en-st>1096 or rank_mode not in('none','top','bottom') or rn not between 1 and 100 or (rank_mode<>'none' and (ar<>'supplier' or ac<>'none')) then raise exception 'unsupported supplier report';end if;
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled and environment='classroom';
 select * into rev from loxada_dw.period_revision r where r.source_id=sid and r.period_start=st and r.period_end=en+1 and r.reconciled_at is not null and (nullif(p->>'revision_id','') is null or r.id=(p->>'revision_id')::uuid) order by r.captured_at desc,r.id limit 1;
 if nullif(p->>'revision_id','') is not null and rev.id is null then raise exception 'revision unavailable';end if;
 with f as (
 select f.inbox_id,f.day,s.supplier_key,f.amount_minor from loxada_dw.fact_supplier_payable f join loxada_dw.dim_supplier s on s.supplier_sk=f.supplier_sk where f.source_id=sid and measure='supplier_payable_minor'
 union all select f.inbox_id,f.day,s.supplier_key,f.amount_minor from loxada_dw.fact_supplier_settlement f join loxada_dw.dim_supplier s on s.supplier_sk=f.supplier_sk where f.source_id=sid and measure in('supplier_settled_minor','supplier_cash_paid_minor','supplier_net_cash_paid_minor')
 union all select f.inbox_id,f.day,s.supplier_key,f.amount_minor from loxada_dw.fact_supplier_advance f join loxada_dw.dim_supplier s on s.supplier_sk=f.supplier_sk where f.source_id=sid and measure in('supplier_advance_minor','supplier_cash_paid_minor','supplier_net_cash_paid_minor')
 union all select f.inbox_id,f.day,s.supplier_key,case when measure='supplier_advance_applied_minor' then f.advance_minor when measure='supplier_credit_applied_minor' then f.credit_minor else f.cash_minor end from loxada_dw.fact_supplier_balance f join loxada_dw.dim_supplier s on s.supplier_sk=f.supplier_sk where f.source_id=sid and ((measure='supplier_credit_applied_minor' and f.credit_minor>0) or (measure='supplier_advance_applied_minor' and f.advance_minor>0) or (measure in('supplier_settled_minor','supplier_cash_paid_minor','supplier_net_cash_paid_minor') and f.cash_minor>0))
 union all select f.inbox_id,f.day,s.supplier_key,case when measure='supplier_net_cash_paid_minor' then -f.amount_minor else f.amount_minor end from loxada_dw.fact_supplier_advance_recovery f join loxada_dw.dim_supplier s on s.supplier_sk=f.supplier_sk where f.source_id=sid and measure in('supplier_advance_recovered_minor','supplier_net_cash_paid_minor')
 ), scoped as (
 select amount_minor,case ar when 'supplier' then supplier_key when 'day' then day::text when 'month' then to_char(day,'YYYY-MM') when 'quarter' then to_char(day,'YYYY')||'-Q'||extract(quarter from day)::text when 'year' then to_char(day,'YYYY') else 'Total' end row_key,
 case ac when 'supplier' then supplier_key when 'day' then day::text when 'month' then to_char(day,'YYYY-MM') when 'quarter' then to_char(day,'YYYY')||'-Q'||extract(quarter from day)::text when 'year' then to_char(day,'YYYY') else 'Total' end col_key
 from f where day between st and en and (sf is null or supplier_key=sf) and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member m where m.source_id=sid and m.revision_id=rev.id and m.inbox_id=f.inbox_id))
 ), grouped as (select row_key,col_key,sum(amount_minor) val,count(*) facts from scoped group by 1,2), ranked as(select *,rank() over(order by case when rank_mode='bottom' then val else -val end) rnk from grouped)
 select count(*),coalesce(jsonb_agg(jsonb_build_object('row',row_key,'column',col_key,'value',val::text,'facts',facts,'rank',case when rank_mode<>'none' then rnk end) order by case when rank_mode='none' then 0 else rnk end,row_key,col_key),'[]') into n,cells from (select * from ranked where rank_mode='none' or rnk<=rn order by case when rank_mode='none' then 0 else rnk end,row_key,col_key limit 2001)x;
 if n>2000 then raise exception 'narrow supplier report';end if;
 return jsonb_build_object('measure',measure,'row',ar,'column',ac,'start',st,'end',en,'coverage',case when rev.id is null then 'unreconciled' else 'reconciled_snapshot' end,'revision_id',rev.id,'captured_at',rev.captured_at,'population','observed suppliers only','cells',cells,'fact_count',coalesce((select sum((c->>'facts')::bigint) from jsonb_array_elements(cells)c),0));
end$function$;
CREATE OR REPLACE FUNCTION loxada_dw.query_merchandise(p_query jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare measure text; axis_row text;axis_col text;period_start_value date;period_end_value date;sku_filter text;customer_filter text;rank_mode text;rank_n integer;sid bigint;result jsonb;grp_count bigint;latest timestamptz;staged bigint;quarantined bigint;rev loxada_dw.period_revision;
begin
 if p_query->>'measure' in('supplier_payable_minor','supplier_settled_minor','supplier_advance_minor','supplier_advance_applied_minor','supplier_cash_paid_minor','supplier_credit_applied_minor','supplier_advance_recovered_minor','supplier_net_cash_paid_minor') then return loxada_dw.query_supplier_finance(p_query);end if;
 if nullif(p_query->>'supplier','') is not null then raise exception 'supplier filter requires supplier measure';end if;
 p_query:=p_query-'supplier';
 if p_query->>'analysis'='prescriptive' then return loxada_dw.replenishment_forecast(p_query);end if;
 if p_query->>'analysis' in ('diagnostic','predictive') then return loxada_dw.analyze_merchandise_history(p_query);end if;
 if jsonb_typeof(p_query) is distinct from 'object' or length(p_query::text)>4000 or exists(select 1 from jsonb_object_keys(p_query) k where k not in ('measure','row','column','start','end','sku','customer','rank','n','revision_id','analysis')) then raise exception 'invalid query';end if;
 measure:=p_query->>'measure';axis_row:=coalesce(p_query->>'row','month');axis_col:=coalesce(p_query->>'column','none');period_start_value:=(p_query->>'start')::date;period_end_value:=(p_query->>'end')::date;sku_filter:=nullif(p_query->>'sku','');customer_filter:=nullif(p_query->>'customer','');rank_mode:=coalesce(p_query->>'rank','none');rank_n:=coalesce((p_query->>'n')::integer,10);
 if measure is null or measure not in('fulfilled_minor','fulfilled_units','fulfilled_orders','fulfilled_buyers','accepted_minor','cash_collected','cash_refunded','shipping_refunded','cash_net','stock_returned','stock_net','stock_received','stock_dispatched','stock_count_loss','stock_recovered','stock_replacement_dispatched','delivered_cost','returned_cost','net_acquisition_cost','recognized_net_sales','management_gross_margin','missing_units','delivery_loss_cost') or axis_row not in('none','day','month','quarter','year','sku','customer') or axis_col not in('none','day','month','quarter','year','sku','customer') or (axis_row=axis_col and axis_row<>'none') or period_start_value is null or period_end_value is null or period_end_value<period_start_value or period_end_value-period_start_value>1096 or rank_mode not in('none','top','bottom') or rank_n not between 1 and 100 or coalesce(length(sku_filter),0)>128 or coalesce(length(customer_filter),0)>128 then raise exception 'unsupported query';end if;
 if rank_mode<>'none' and (axis_row not in('sku','customer') or axis_col<>'none') then raise exception 'ranking requires one SKU/customer axis';end if;
 if measure in('cash_collected','cash_net','shipping_refunded') and (axis_row in('sku','customer') or axis_col in('sku','customer') or sku_filter is not null or customer_filter is not null) then raise exception 'cash not allocated to these dimensions';end if;
 if measure like 'stock_%' and (axis_row='customer' or axis_col='customer' or customer_filter is not null) then raise exception 'stock not customer-scoped';end if;
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled and environment='classroom';
 if nullif(p_query->>'revision_id','') is not null then
 select * into strict rev from loxada_dw.period_revision where source_id=sid and id=(p_query->>'revision_id')::uuid and reconciled_at is not null and loxada_dw.period_revision.period_start=period_start_value and loxada_dw.period_revision.period_end=period_end_value+1;
 else
 select * into rev from loxada_dw.period_revision pr where pr.source_id=sid and pr.period_start=period_start_value and pr.period_end=period_end_value+1 and pr.reconciled_at is not null order by pr.captured_at desc,pr.id limit 1;
 end if;
 if measure in('recognized_net_sales','management_gross_margin') and rev.id is null then
 return jsonb_build_object('measure',measure,'row',axis_row,'column',axis_col,'coverage','unreconciled','cells','[]'::jsonb,'limitation','A reconciled exact period with complete recognition evidence is required.');
 end if;
 if measure='management_gross_margin' and exists(select 1 from loxada_dw.fact_fulfilled_sale fs join loxada_dw.period_revision_member rm on rm.inbox_id=fs.inbox_id and rm.source_id=sid and rm.revision_id=rev.id where not exists(select 1 from loxada_dw.fact_sale_cost sc join loxada_dw.period_revision_member rc on rc.inbox_id=sc.inbox_id and rc.source_id=sid and rc.revision_id=rev.id where sc.fulfillment_inbox_id=fs.inbox_id and sc.cost_kind='delivery')) then
 return jsonb_build_object('measure',measure,'row',axis_row,'column',axis_col,'coverage','reconciled_snapshot','revision_id',rev.id,'captured_at',rev.captured_at,'cells','[]'::jsonb,'limitation','Delivered acquisition cost coverage is incomplete.');
 end if;
 if measure in('recognized_net_sales','management_gross_margin') and exists(select 1 from loxada_dw.fact_customer_refund rf join loxada_dw.fact_fulfilled_sale fs on fs.order_line_inbox_id=rf.line_inbox_id where rf.source_id=sid and not exists(select 1 from loxada_dw.fact_delivery_shortfall ds join loxada_dw.period_revision_member rm on rm.inbox_id=ds.inbox_id and rm.source_id=sid and rm.revision_id=rev.id where ds.refund_inbox_id=rf.inbox_id) and greatest(rf.day,fs.day) between period_start_value and period_end_value and (exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=rf.inbox_id) or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=fs.inbox_id)) and not exists(select 1 from loxada_dw.fact_sale_adjustment sa join loxada_dw.period_revision_member rm on rm.inbox_id=sa.inbox_id and rm.source_id=sid and rm.revision_id=rev.id where sa.refund_inbox_id=rf.inbox_id)) then
 return jsonb_build_object('measure',measure,'row',axis_row,'column',axis_col,'coverage','reconciled_snapshot','revision_id',rev.id,'captured_at',rev.captured_at,'cells','[]'::jsonb,'limitation','A refund associated with a recognized sale lacks classified adjustment evidence in this revision.');
 end if;
 select max(applied_at),count(*) filter(where applied_at is null) into latest,staged from loxada_dw.inbox where source_id=sid;
 select count(*) into quarantined from loxada_link.event_quarantine where source_namespace='merch-v3-classroom';
 with f as (
 select f.day,s.sku_key,c.customer_key,o.order_key,case when measure='fulfilled_units' then f.quantity::numeric else f.net_minor::numeric end value
 from loxada_dw.fact_fulfilled_sale f join loxada_dw.fact_order_line o on o.inbox_id=f.order_line_inbox_id join loxada_dw.dim_sku s on s.sku_sk=f.sku_sk join loxada_dw.dim_customer c on c.customer_sk=f.customer_sk
 where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and measure in('fulfilled_minor','fulfilled_units','fulfilled_orders','fulfilled_buyers','recognized_net_sales','management_gross_margin')
 union all select f.day,s.sku_key,c.customer_key,f.order_key,f.net_minor::numeric from loxada_dw.fact_order_line f join loxada_dw.dim_sku s on s.sku_sk=f.sku_sk join loxada_dw.dim_customer c on c.customer_sk=f.customer_sk where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and measure='accepted_minor'
 union all select f.day,null,null,null,f.signed_minor::numeric from loxada_dw.fact_money f where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and measure in('cash_collected','cash_net') and f.kind='charge'
 union all select f.day,case when measure='cash_refunded' then s.sku_key end,case when measure='cash_refunded' then c.customer_key end,o.order_key,case when measure='cash_refunded' then -f.signed_minor::numeric else f.signed_minor::numeric end from loxada_dw.fact_customer_refund f join loxada_dw.fact_order_line o on o.inbox_id=f.line_inbox_id join loxada_dw.dim_sku s on s.sku_sk=o.sku_sk join loxada_dw.dim_customer c on c.customer_sk=o.customer_sk where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and measure in('cash_refunded','cash_net')
 union all select f.day,s.sku_key,null,null,case when measure in('stock_dispatched','stock_count_loss','stock_replacement_dispatched') then -f.quantity::numeric else f.quantity::numeric end from loxada_dw.fact_stock_movement f join loxada_dw.dim_sku s on s.sku_sk=f.sku_sk where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and measure like 'stock_%' and (measure='stock_net' or (measure='stock_received' and f.movement_kind='receipt') or (measure='stock_returned' and f.movement_kind='return') or (measure='stock_dispatched' and f.movement_kind='dispatch') or (measure='stock_count_loss' and f.movement_kind='count_loss') or (measure='stock_recovered' and f.movement_kind='recovery') or (measure='stock_replacement_dispatched' and f.movement_kind='replacement_dispatch'))
 union all select f.day,s.sku_key,c.customer_key,o.order_key,case when measure='management_gross_margin' then case when f.cost_kind='return' then f.cost_minor::numeric else -f.cost_minor::numeric end when measure='net_acquisition_cost' and f.cost_kind='return' then -f.cost_minor::numeric else f.cost_minor::numeric end from loxada_dw.fact_sale_cost f join loxada_dw.fact_fulfilled_sale fs on fs.inbox_id=f.fulfillment_inbox_id join loxada_dw.fact_order_line o on o.inbox_id=fs.order_line_inbox_id join loxada_dw.dim_sku s on s.sku_sk=fs.sku_sk join loxada_dw.dim_customer c on c.customer_sk=fs.customer_sk where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and (measure in('net_acquisition_cost','management_gross_margin') or (measure='delivered_cost' and f.cost_kind='delivery') or (measure='returned_cost' and f.cost_kind='return'))
 union all select f.day,null,null,f.order_key,case when measure='cash_net' then f.signed_minor::numeric else -f.signed_minor::numeric end from loxada_dw.fact_shipping_refund f where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and measure in('shipping_refunded','cash_net')
 union all select f.day,s.sku_key,c.customer_key,o.order_key,-f.reduction_minor::numeric from loxada_dw.fact_sale_adjustment f join loxada_dw.fact_fulfilled_sale fs on fs.inbox_id=f.fulfillment_inbox_id join loxada_dw.fact_order_line o on o.inbox_id=fs.order_line_inbox_id join loxada_dw.dim_sku s on s.sku_sk=fs.sku_sk join loxada_dw.dim_customer c on c.customer_sk=fs.customer_sk where f.source_id=sid and exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id) and measure in('recognized_net_sales','management_gross_margin')
 union all select f.day,s.sku_key,c.customer_key,o.order_key,case when measure='missing_units' then f.missing_quantity::numeric else f.missing_cost_minor::numeric end from loxada_dw.fact_delivery_shortfall f join loxada_dw.fact_order_line o on o.inbox_id=f.order_line_inbox_id join loxada_dw.dim_sku s on s.sku_sk=o.sku_sk join loxada_dw.dim_customer c on c.customer_sk=o.customer_sk where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and measure in('missing_units','delivery_loss_cost')
 ), scoped as (
 select *,case axis_row when 'day' then day::text when 'month' then to_char(day,'YYYY-MM') when 'quarter' then to_char(day,'YYYY')||'-Q'||extract(quarter from day)::text when 'year' then to_char(day,'YYYY') when 'sku' then sku_key when 'customer' then customer_key else 'Total' end row_key,
 case axis_col when 'day' then day::text when 'month' then to_char(day,'YYYY-MM') when 'quarter' then to_char(day,'YYYY')||'-Q'||extract(quarter from day)::text when 'year' then to_char(day,'YYYY') when 'sku' then sku_key when 'customer' then customer_key else 'Total' end col_key
 from f where day between period_start_value and period_end_value and (sku_filter is null or sku_key=sku_filter) and (customer_filter is null or customer_key=customer_filter)
 ), grouped as (
 select row_key,col_key,case when measure='fulfilled_orders' then count(distinct order_key)::numeric when measure='fulfilled_buyers' then count(distinct customer_key)::numeric else sum(value) end val,count(*) fact_count from scoped group by row_key,col_key
 ), ranked as (
 select *,rank() over(order by case when rank_mode='bottom' then val else -val end) competition_rank from grouped
 ), selected as (select * from ranked where rank_mode='none' or competition_rank<=rank_n)
 select count(*),jsonb_build_object('measure',measure,'row',axis_row,'column',axis_col,'start',period_start_value,'end',period_end_value,'population','observed facts only','coverage',case when rev.id is null then 'unreconciled' else 'reconciled_snapshot' end,'revision_id',rev.id,'captured_at',rev.captured_at,'last_applied_at',latest,'staged_events',staged,'quarantined_events',quarantined,'fact_count',(select count(*) from scoped),'cells',coalesce((select jsonb_agg(jsonb_build_object('row',row_key,'column',col_key,'value',val::text,'facts',fact_count,'rank',case when rank_mode<>'none' then competition_rank end) order by case when rank_mode='none' then 0 else competition_rank end,row_key,col_key) from (select * from selected order by case when rank_mode='none' then 0 else competition_rank end,row_key,col_key limit 2001) x),'[]')) into grp_count,result from selected;
 if grp_count>2000 then raise exception 'result too large; narrow query';end if;
 return result;
end$function$;