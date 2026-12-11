begin;
do $$
declare sid bigint;stamp text;sup text:=gen_random_uuid()::text;pk text:=gen_random_uuid()::text;sk text:=gen_random_uuid()::text;pay jsonb;settle jsonb;common jsonb;pay_id bigint;set_id bigint;deferred boolean:=false;d date;
begin
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled;
 stamp:=to_char(clock_timestamp() at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"');d:=(clock_timestamp() at time zone 'Asia/Manila')::date;
 common:=jsonb_build_object('contract_version',1,'schema_version',1,'source_namespace','merch-v3-classroom','environment','classroom','department','merchandise','entity_version',1,'occurred_at',stamp,'recorded_at',stamp);
 pay:=common||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','supplier.payable.recognized','entity_type','supplier_payable','entity_id',pk,'effect_key','payable:'||pk,'payload',jsonb_build_object('amount_minor','700000','commitment_key',gen_random_uuid()::text,'currency','PHP','due_on',(d+15)::text,'receipt_key',gen_random_uuid()::text,'supplier_key',sup));
 settle:=common||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','supplier.settlement.confirmed','entity_type','supplier_settlement','entity_id',sk,'effect_key','settlement:'||sk,'payload',jsonb_build_object('amount_minor','700000','currency','PHP','payable_key',pk,'provider_effect_key','supplier-payable:'||pk,'supplier_key',sup));
 set_id:=loxada_dw.stage_event(sid,settle);
 begin perform loxada_dw.apply_event(set_id);exception when sqlstate '55000' then deferred:=true;end;
 if not deferred then raise exception 'out of order settlement was not deferred';end if;
 pay_id:=loxada_dw.stage_event(sid,pay);perform loxada_dw.apply_event(pay_id);perform loxada_dw.apply_event(set_id);
 if loxada_dw.apply_event(set_id) or loxada_dw.stage_event(sid,settle)<>set_id then raise exception 'duplicate settlement';end if;
 if not exists(select 1 from loxada_dw.fact_supplier_settlement s join loxada_dw.fact_supplier_payable p on p.inbox_id=s.payable_inbox_id where p.payable_key=pk and s.amount_minor=p.amount_minor and s.amount_minor=700000) then raise exception 'supplier reconciliation failed';end if;
 if exists(select 1 from loxada_dw.fact_money where inbox_id in(pay_id,set_id)) then raise exception 'supplier liability mixed with customer charges';end if;
end$$;
select 'passed: payable vs settlement, dependency staging, replay and exact reconciliation' result;
rollback;