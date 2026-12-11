-- Enforce agreed advance dependency and defer residual cash until prior allocations are loaded.
CREATE OR REPLACE FUNCTION loxada_dw.apply_event(p_id bigint)
 RETURNS boolean
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'loxada_dw'
AS $function$
declare e loxada_dw.inbox%rowtype; p jsonb; d date; ck bigint; sk bigint; ok bigint; line loxada_dw.fact_order_line%rowtype; supplier_dim bigint; payable loxada_dw.fact_supplier_payable%rowtype; charge_row loxada_dw.fact_money%rowtype; amt bigint;fulfilled loxada_dw.fact_fulfilled_sale%rowtype;movement loxada_dw.fact_stock_movement%rowtype;initial_cost loxada_dw.fact_sale_cost%rowtype;refund_fact loxada_dw.fact_customer_refund%rowtype;rq bigint;mq bigint;rv bigint;mv bigint;rc bigint;mc bigint;adv loxada_dw.fact_supplier_advance;intent loxada_hq.procurement_intent;terminal_at timestamptz;offset_amount bigint;cash_amount bigint;fee_before bigint;fee_qty bigint;fee_total bigint;credit_amount bigint;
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
   if adv.supplier_sk<>supplier_dim or adv.commitment_key<>payable.commitment_key or d<adv.day or offset_amount+coalesce((select sum(b.advance_minor) from loxada_dw.fact_supplier_balance b where b.advance_inbox_id=adv.inbox_id),0)>adv.amount_minor then raise exception 'advance allocation mismatch';end if;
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