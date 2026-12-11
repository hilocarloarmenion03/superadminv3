alter table loxada_dw.fact_stock_movement drop constraint fact_stock_movement_check,add check ((movement_kind in ('receipt','return','recovery') and quantity>0) or (movement_kind in ('dispatch','count_loss','replacement_dispatch') and quantity<0));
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
   if (p->>k) !~ '^-?[1-9][0-9]{0,18}$' or ((p->>k)::bigint>0) is distinct from (p->>'movement_kind' in ('receipt','return','recovery')) then raise exception 'invalid stock delta';end if;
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
end $function$;
CREATE OR REPLACE FUNCTION loxada_dw.query_merchandise(p_query jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare measure text; axis_row text;axis_col text;period_start_value date;period_end_value date;sku_filter text;customer_filter text;rank_mode text;rank_n integer;sid bigint;result jsonb;grp_count bigint;latest timestamptz;staged bigint;quarantined bigint;rev loxada_dw.period_revision;
begin
 if p_query->>'measure' in('supplier_payable_minor','supplier_settled_minor') then return loxada_dw.query_supplier_finance(p_query);end if;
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
end$function$;;
