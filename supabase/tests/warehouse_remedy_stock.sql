begin;
do $$
declare sid bigint;stamp text;d date;sku text:=gen_random_uuid()::text;base jsonb;e jsonb;k bigint;q jsonb;r jsonb;kind text;qty text;ref text;
begin
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled;
 stamp:=to_char(clock_timestamp() at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"');d:=(clock_timestamp() at time zone 'Asia/Manila')::date;
 base:=jsonb_build_object('contract_version',1,'schema_version',1,'source_namespace','merch-v3-classroom','environment','classroom','department','merchandise','entity_version',1,'occurred_at',stamp,'recorded_at',stamp);
 for kind,qty in select * from (values('receipt','10'),('dispatch','-3'),('count_loss','-2'),('replacement_dispatch','-1'),('recovery','1'))v loop
 ref:=gen_random_uuid()::text;
 e:=base||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','stock.movement.recorded','entity_type','stock_movement','entity_id',ref,'effect_key','stock:'||ref,'payload',jsonb_build_object('currency','PHP','movement_kind',kind,'quantity',qty,'sku_id',sku,'source_record_key',gen_random_uuid()::text,'unit','each'));
 k:=loxada_dw.stage_event(sid,e);perform loxada_dw.apply_event(k);
 if loxada_dw.apply_event(k) then raise exception 'duplicate movement';end if;
 end loop;
 q:=jsonb_build_object('measure','stock_net','row','sku','column','none','start',d,'end',d,'sku',sku);
 r:=loxada_dw.query_merchandise(q);if r->'cells'->0->>'value'<>'5' then raise exception 'net stock movement';end if;
 r:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','stock_dispatched'));if r->'cells'->0->>'value'<>'3' then raise exception 'customer dispatch contaminated';end if;
 r:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','stock_count_loss'));if r->'cells'->0->>'value'<>'2' then raise exception 'count loss';end if;
 r:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','stock_replacement_dispatched'));if r->'cells'->0->>'value'<>'1' then raise exception 'replacement dispatch';end if;
 r:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','stock_recovered'));if r->'cells'->0->>'value'<>'1' then raise exception 'recovered stock';end if;
 if exists(select 1 from loxada_dw.fact_fulfilled_sale f join loxada_dw.dim_sku s on s.sku_sk=f.sku_sk where s.sku_key=sku) then raise exception 'false sale';end if;
end$$;
select 'passed: stock-loss, replacement and recovery facts, replay and separate stock measures' result;
rollback;