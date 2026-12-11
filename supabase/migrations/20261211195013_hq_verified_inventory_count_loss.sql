alter table loxada_dw.fact_stock_movement drop constraint fact_stock_movement_check,add check ((movement_kind in ('receipt','return') and quantity>0) or (movement_kind in ('dispatch','count_loss') and quantity<0));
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
  if p_event->>'entity_type' is distinct from 'stock_movement' or coalesce(p->>'movement_kind','') not in ('receipt','dispatch','return','count_loss') then raise exception 'invalid stock movement';end if;
 when 'supplier.payable.recognized' then
  expected:=array['amount_minor','commitment_key','currency','due_on','receipt_key','supplier_key'];
  if p_event->>'entity_type' is distinct from 'supplier_payable' then raise exception 'wrong payable entity';end if;
 when 'supplier.settlement.confirmed' then
  expected:=array['amount_minor','currency','payable_key','provider_effect_key','supplier_key'];
  if p_event->>'entity_type' is distinct from 'supplier_settlement' then raise exception 'wrong settlement entity';end if;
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
   if (p->>k) !~ '^-?[1-9][0-9]{0,18}$' or ((p->>k)::bigint>0) is distinct from (p->>'movement_kind' in ('receipt','return')) then raise exception 'invalid stock delta';end if;
  elsif k in ('quantity','net_minor','signed_minor','amount_minor','cost_minor','reduction_minor','missing_cost_minor','missing_minor','missing_quantity','received_cost_minor','received_minor','received_quantity') then
   if (p->>k) !~ '^(0|[1-9][0-9]{0,18})$' then raise exception 'invalid integer'; end if;
   if (p->>k)::bigint<0 or (k not in ('net_minor','cost_minor','reduction_minor','missing_cost_minor','missing_minor','missing_quantity','received_cost_minor','received_minor','received_quantity') and (p->>k)::bigint=0) then raise exception 'invalid amount or quantity'; end if;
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
end $function$;;
