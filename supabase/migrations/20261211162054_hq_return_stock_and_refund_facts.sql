alter table loxada_dw.fact_stock_movement drop constraint fact_stock_movement_check,drop constraint fact_stock_movement_movement_kind_check,add check((movement_kind in('receipt','return') and quantity>0) or (movement_kind='dispatch' and quantity<0));
create table loxada_dw.fact_customer_refund(inbox_id bigint primary key references loxada_dw.inbox(id),source_id bigint not null references loxada_dw.source_registry(source_id),refund_key text not null,charge_inbox_id bigint not null references loxada_dw.fact_money(inbox_id),line_inbox_id bigint not null references loxada_dw.fact_order_line(inbox_id),day date not null references loxada_dw.dim_date(day),signed_minor bigint not null check(signed_minor<0),provider_effect_key text not null,unique(source_id,refund_key),unique(source_id,provider_effect_key));
alter table loxada_dw.fact_customer_refund enable row level security;
revoke all on loxada_dw.fact_customer_refund from public,anon,authenticated,service_role;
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
  if p_event->>'entity_type' is distinct from 'stock_movement' or coalesce(p->>'movement_kind','') not in ('receipt','dispatch','return') then raise exception 'invalid stock movement';end if;
 when 'supplier.payable.recognized' then
  expected:=array['amount_minor','commitment_key','currency','due_on','receipt_key','supplier_key'];
  if p_event->>'entity_type' is distinct from 'supplier_payable' then raise exception 'wrong payable entity';end if;
 when 'supplier.settlement.confirmed' then
  expected:=array['amount_minor','currency','payable_key','provider_effect_key','supplier_key'];
  if p_event->>'entity_type' is distinct from 'supplier_settlement' then raise exception 'wrong settlement entity';end if;
 when 'customer.refund.confirmed' then
 expected:=array['amount_minor','charge_key','currency','order_line_key','provider_effect_key'];
 if p_event->>'entity_type' is distinct from 'refund_operation' then raise exception 'invalid refund entity';end if;
 else raise exception 'unknown event type';
 end case;
 if keys is distinct from expected or p->>'currency' is distinct from 'PHP' then raise exception 'invalid payload scope'; end if;
 foreach k in array expected loop
  if jsonb_typeof(p->k) is distinct from 'string' then raise exception 'payload field must be string'; end if;
  if k='quantity' and p_event->>'event_type'='stock.movement.recorded' then
   if (p->>k) !~ '^-?[1-9][0-9]{0,18}$' or ((p->>k)::bigint>0) is distinct from (p->>'movement_kind' in ('receipt','return')) then raise exception 'invalid stock delta';end if;
  elsif k in ('quantity','net_minor','signed_minor','amount_minor') then
   if (p->>k) !~ '^(0|[1-9][0-9]{0,18})$' then raise exception 'invalid integer'; end if;
   if (p->>k)::bigint<0 or (k<>'net_minor' and (p->>k)::bigint=0) then raise exception 'invalid amount or quantity'; end if;
  elsif k='due_on' then if (p->>k) !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' or ((p->>k)::date)::text<>p->>k then raise exception 'invalid due date';end if;
  elsif k='unit' then if p->>k<>'each' then raise exception 'invalid unit'; end if;
  elsif k not in ('currency','kind','movement_kind') and (p->>k) !~ '^[A-Za-z0-9][A-Za-z0-9._:-]{0,127}$' then raise exception 'invalid payload identity';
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
declare e loxada_dw.inbox%rowtype; p jsonb; d date; ck bigint; sk bigint; ok bigint; line loxada_dw.fact_order_line%rowtype; supplier_dim bigint; payable loxada_dw.fact_supplier_payable%rowtype; charge_row loxada_dw.fact_money%rowtype; amt bigint;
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
  select * into line from loxada_dw.fact_order_line where source_id=e.source_id and order_line_key=p->>'order_line_id';
  if not found then raise exception 'order dependency not applied' using errcode='55000'; end if;
  if (line.quantity,line.net_minor) is distinct from ((p->>'quantity')::bigint,(p->>'net_minor')::bigint) or d<line.day then raise exception 'fulfillment mismatch'; end if;
  insert into loxada_dw.fact_fulfilled_sale values(e.id,e.source_id,p->>'shipment_line_id',line.inbox_id,d,line.customer_sk,line.sku_sk,line.offer_sk,line.quantity,line.net_minor,'PHP');
 when 'money.verified' then
  insert into loxada_dw.fact_money values(e.id,e.source_id,e.envelope->>'entity_id',p->>'provider_account_key',p->>'provider_effect_id',d,p->>'kind',(p->>'signed_minor')::bigint,'PHP');
 when 'stock.movement.recorded' then
  insert into loxada_dw.dim_sku(source_id,sku_key) values(e.source_id,p->>'sku_id') on conflict do nothing;
  select sku_sk into strict sk from loxada_dw.dim_sku where source_id=e.source_id and sku_key=p->>'sku_id';
  insert into loxada_dw.fact_stock_movement(inbox_id,source_id,movement_key,sku_sk,day,movement_kind,quantity,source_record_key) values(e.id,e.source_id,e.envelope->>'entity_id',sk,d,p->>'movement_kind',(p->>'quantity')::bigint,p->>'source_record_key');
 when 'supplier.payable.recognized' then
  insert into loxada_dw.dim_supplier(source_id,supplier_key) values(e.source_id,p->>'supplier_key') on conflict do nothing;
  select supplier_sk into strict supplier_dim from loxada_dw.dim_supplier where source_id=e.source_id and supplier_key=p->>'supplier_key';
  if (p->>'due_on')::date<d then raise exception 'due date precedes payable';end if;
  insert into loxada_dw.fact_supplier_payable(inbox_id,source_id,payable_key,supplier_sk,receipt_key,commitment_key,day,due_on,amount_minor,currency) values(e.id,e.source_id,e.envelope->>'entity_id',supplier_dim,p->>'receipt_key',p->>'commitment_key',d,(p->>'due_on')::date,(p->>'amount_minor')::bigint,'PHP');
 when 'supplier.settlement.confirmed' then
  select * into payable from loxada_dw.fact_supplier_payable where source_id=e.source_id and payable_key=p->>'payable_key';
  if not found then raise exception 'payable dependency not applied' using errcode='55000';end if;
  select supplier_sk into strict supplier_dim from loxada_dw.dim_supplier where source_id=e.source_id and supplier_key=p->>'supplier_key';
  if payable.supplier_sk<>supplier_dim or payable.amount_minor<>(p->>'amount_minor')::bigint or d<payable.day then raise exception 'settlement mismatch';end if;
  insert into loxada_dw.fact_supplier_settlement(inbox_id,source_id,settlement_key,payable_inbox_id,supplier_sk,day,amount_minor,currency,provider_effect_key) values(e.id,e.source_id,e.envelope->>'entity_id',payable.inbox_id,supplier_dim,d,payable.amount_minor,'PHP',p->>'provider_effect_key');
 when 'customer.refund.confirmed' then
 select * into charge_row from loxada_dw.fact_money where source_id=e.source_id and money_event_key=p->>'charge_key' and kind='charge' for update;
 if not found then raise exception 'charge dependency not applied' using errcode='55000';end if;
 select * into line from loxada_dw.fact_order_line where source_id=e.source_id and order_line_key=p->>'order_line_key' for update;
 if not found then raise exception 'order dependency not applied' using errcode='55000';end if;
 amt:=(p->>'amount_minor')::bigint;
 if d<charge_row.day or d<line.day or amt+coalesce((select -sum(signed_minor) from loxada_dw.fact_customer_refund where charge_inbox_id=charge_row.inbox_id),0)>charge_row.signed_minor or amt+coalesce((select -sum(signed_minor) from loxada_dw.fact_customer_refund where line_inbox_id=line.inbox_id),0)>line.net_minor then raise exception 'refund cap or date invalid';end if;
 insert into loxada_dw.fact_customer_refund values(e.id,e.source_id,e.envelope->>'entity_id',charge_row.inbox_id,line.inbox_id,d,-amt,p->>'provider_effect_key');
 else raise exception 'unknown event';
 end case;
 update loxada_dw.inbox set applied_at=now() where id=e.id;
 return true;
end $function$;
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
  if jsonb_typeof(member) is distinct from 'object' or (select count(*) from jsonb_object_keys(member))<>3 or not(member ?& array['event_id','event_type','payload_hash']) or coalesce(member->>'payload_hash','') !~ '^[a-f0-9]{64}$' or coalesce(member->>'event_type','') not in ('order.line.accepted','sale.line.fulfilled','money.verified','stock.movement.recorded','supplier.payable.recognized','supplier.settlement.confirmed','customer.refund.confirmed') then raise exception 'invalid member';end if;
  insert into loxada_dw.source_batch_member(source_id,batch_id,event_id,event_type,payload_hash) values(sid,bid,(member->>'event_id')::uuid,member->>'event_type',member->>'payload_hash') on conflict(source_id,batch_id,event_id) do nothing;
 end loop;
 if (select count(*) from loxada_dw.source_batch_member where source_id=sid and batch_id=bid)<>expected_count then raise exception 'duplicate member';end if;
 select count(*) filter(where i.id is null or i.applied_at is null),count(*) filter(where i.id is not null and (i.event_type<>m.event_type or encode(sha256(convert_to((i.envelope->'payload')::text,'UTF8')),'hex')<>m.payload_hash)) into missing_count,conflicts
 from loxada_dw.source_batch_member m left join loxada_dw.inbox i on i.source_id=m.source_id and i.event_id=m.event_id::text where m.source_id=sid and m.batch_id=bid;
 if conflicts>0 then return jsonb_build_object('status','rejected','batch_id',bid,'fingerprint',hash,'count',expected_count);end if;
 if missing_count>0 then return jsonb_build_object('status','staged','batch_id',bid,'fingerprint',hash,'count',expected_count,'missing',missing_count);end if;
 update loxada_dw.source_batch set reconciled_at=clock_timestamp() where source_id=sid and batch_id=bid;
 return jsonb_build_object('status','accepted','batch_id',bid,'fingerprint',hash,'count',expected_count);
end$function$;;
