begin;
do $$
declare sid bigint; stamp text; sku text:=gen_random_uuid()::text; e jsonb; eid text; rid text; first bigint; second bigint; rejected boolean:=false;
begin
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled;
 stamp:=to_char(clock_timestamp() at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"');eid:=gen_random_uuid()::text;rid:=gen_random_uuid()::text;
 e:=jsonb_build_object('contract_version',1,'schema_version',1,'source_namespace','merch-v3-classroom','environment','classroom','department','merchandise','event_id',eid,'event_type','stock.movement.recorded','entity_type','stock_movement','entity_id',rid,'entity_version',1,'effect_key','stock:'||rid,'occurred_at',stamp,'recorded_at',stamp,'payload',jsonb_build_object('currency','PHP','movement_kind','receipt','quantity','70','sku_id',sku,'source_record_key',gen_random_uuid()::text,'unit','each'));
 first:=loxada_dw.stage_event(sid,e);perform loxada_dw.apply_event(first);
 if loxada_dw.stage_event(sid,e)<>first or loxada_dw.apply_event(first) then raise exception 'replay';end if;
 eid:=gen_random_uuid()::text;rid:=gen_random_uuid()::text;
 e:=e||jsonb_build_object('event_id',eid,'entity_id',rid,'effect_key','stock:'||rid,'payload',jsonb_build_object('currency','PHP','movement_kind','dispatch','quantity','-20','sku_id',sku,'source_record_key',gen_random_uuid()::text,'unit','each'));
 second:=loxada_dw.stage_event(sid,e);perform loxada_dw.apply_event(second);
 if (select sum(quantity) from loxada_dw.fact_stock_movement f join loxada_dw.dim_sku s on s.sku_sk=f.sku_sk where s.sku_key=sku)<>50 then raise exception 'stock movement reconciliation';end if;
 begin perform loxada_dw.stage_event(sid,e||jsonb_build_object('payload',(e->'payload')||jsonb_build_object('quantity','20')));exception when raise_exception then rejected:=true;end;
 if not rejected then raise exception 'positive dispatch accepted';end if;
end$$;
select 'passed: typed stock fact, receipt plus dispatch, replay, sign validation and balance' result;
rollback;