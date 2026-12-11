begin;
do $$
declare sid bigint;stamp text;d date;sku text:=gen_random_uuid()::text;cust text:=gen_random_uuid()::text;oid text:=gen_random_uuid()::text;line_key text:=gen_random_uuid()::text;charge text:=gen_random_uuid()::text;rid text:=gen_random_uuid()::text;movement text:=gen_random_uuid()::text;base jsonb;e jsonb;k bigint;q jsonb;result jsonb;
begin
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled;
 stamp:=to_char(clock_timestamp() at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"');d:=(clock_timestamp() at time zone 'Asia/Manila')::date;
 base:=jsonb_build_object('contract_version',1,'schema_version',1,'source_namespace','merch-v3-classroom','environment','classroom','department','merchandise','entity_version',1,'occurred_at',stamp,'recorded_at',stamp);
 e:=base||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','order.line.accepted','entity_type','order_line','entity_id',line_key,'effect_key','accept:'||line_key,'payload',jsonb_build_object('currency','PHP','customer_key',cust,'net_minor','25000','offer_version_id',gen_random_uuid()::text,'order_id',oid,'quantity','2','sku_id',sku,'unit','each'));
 perform loxada_dw.apply_event(loxada_dw.stage_event(sid,e));
 e:=base||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','money.verified','entity_type','money_event','entity_id',charge,'effect_key','money:'||charge,'payload',jsonb_build_object('currency','PHP','kind','charge','provider_account_key','classroom-sandbox','provider_effect_id',gen_random_uuid()::text,'signed_minor','30000'));
 perform loxada_dw.apply_event(loxada_dw.stage_event(sid,e));
 e:=base||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','customer.refund.confirmed','entity_type','refund_operation','entity_id',rid,'effect_key','refund:'||rid,'payload',jsonb_build_object('amount_minor','12500','charge_key',charge,'currency','PHP','order_line_key',line_key,'provider_effect_key','classroom-refund:'||rid));
 k:=loxada_dw.stage_event(sid,e);perform loxada_dw.apply_event(k);
 if loxada_dw.apply_event(k) then raise exception 'refund replay';end if;
 e:=base||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','stock.movement.recorded','entity_type','stock_movement','entity_id',movement,'effect_key','stock:'||movement,'payload',jsonb_build_object('currency','PHP','movement_kind','return','quantity','1','sku_id',sku,'source_record_key',rid,'unit','each'));
 perform loxada_dw.apply_event(loxada_dw.stage_event(sid,e));
 q:=jsonb_build_object('measure','cash_refunded','row','sku','column','none','start',d,'end',d,'sku',sku);
 result:=loxada_dw.query_merchandise(q);
 if result->'cells'->0->>'value'<>'12500' then raise exception 'refund measure';end if;
 result:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','stock_returned'));
 if result->'cells'->0->>'value'<>'1' then raise exception 'returned stock measure';end if;
 if not exists(select 1 from loxada_dw.fact_customer_refund where refund_key=rid and signed_minor=-12500) then raise exception 'negative refund fact';end if;
 e:=base||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','shipping.refund.confirmed','entity_type','refund_operation','entity_id',gen_random_uuid()::text,'effect_key','shipping-refund:'||gen_random_uuid(),'payload',jsonb_build_object('amount_minor','5000','charge_key',charge,'currency','PHP','order_id',oid,'obligation_id',gen_random_uuid()::text,'provider_effect_key','classroom-refund:'||gen_random_uuid()));
 k:=loxada_dw.stage_event(sid,e);perform loxada_dw.apply_event(k);
 if loxada_dw.apply_event(k) then raise exception 'shipping refund replay';end if;
 q:=jsonb_build_object('measure','shipping_refunded','row','none','column','none','start',d,'end',d);
 result:=loxada_dw.query_merchandise(q);if result->'cells'->0->>'value'<>'5000' then raise exception 'shipping measure';end if;
 result:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','cash_net'));if result->'cells'->0->>'value'<>'12500' then raise exception 'combined cash net';end if;
 begin
 e:=e||jsonb_build_object('event_id',gen_random_uuid()::text,'entity_id',gen_random_uuid()::text,'effect_key','shipping-refund:'||gen_random_uuid(),'payload',(e->'payload')||jsonb_build_object('amount_minor','12501','provider_effect_key','classroom-refund:'||gen_random_uuid()));
 perform loxada_dw.apply_event(loxada_dw.stage_event(sid,e));raise exception 'cap bypassed' using errcode='P0002';
 exception when raise_exception then null;
 end;
end$$;
select 'passed: separate shipping refund fact, replay, combined cash net and aggregate refund cap' result;
rollback;