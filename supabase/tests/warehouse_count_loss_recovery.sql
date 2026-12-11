-- Rollback-only warehouse handler test, not a signed network exchange.
begin;
do $test$
declare sid bigint;sk text:=gen_random_uuid()::text;loss text:=gen_random_uuid()::text;mk text;common jsonb;e jsonb;rec jsonb;k bigint;rk bigint;bad jsonb;denied boolean;q jsonb;v jsonb;stamp timestamptz:=clock_timestamp();d date;
begin
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled;
 d:=(stamp at time zone 'Asia/Manila')::date;
 common:=jsonb_build_object('contract_version',1,'schema_version',1,'source_namespace','merch-v3-classroom','environment','classroom','department','merchandise','entity_version',1,'occurred_at',to_char(stamp at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"'),'recorded_at',to_char(stamp at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"'),'event_type','stock.movement.recorded','entity_type','stock_movement');
 e:=common||jsonb_build_object('event_id',gen_random_uuid()::text,'entity_id',loss,'effect_key','stock:'||loss,'payload',jsonb_build_object('currency','PHP','movement_kind','count_loss','quantity','-3','sku_id',sk,'source_record_key',gen_random_uuid()::text,'unit','each'));
 mk:=gen_random_uuid()::text;
 rec:=common||jsonb_build_object('event_id',gen_random_uuid()::text,'entity_id',mk,'effect_key','stock:'||mk,'payload',jsonb_build_object('currency','PHP','movement_kind','count_recovery','quantity','1','sku_id',sk,'source_record_key',gen_random_uuid()::text,'loss_movement_id',loss,'unit','each'));
 rk:=loxada_dw.stage_event(sid,rec);
 denied:=false;begin perform loxada_dw.apply_event(rk);exception when sqlstate '55000' then denied:=true;end;if not denied then raise exception 'missing original loss allowed';end if;
 k:=loxada_dw.stage_event(sid,e);perform loxada_dw.apply_event(k);
 perform loxada_dw.apply_event(rk);if loxada_dw.apply_event(rk) then raise exception 'duplicate recovery';end if;
 mk:=gen_random_uuid()::text;
 bad:=rec||jsonb_build_object('event_id',gen_random_uuid()::text,'entity_id',mk,'effect_key','stock:'||mk,'payload',(rec->'payload')||jsonb_build_object('quantity','3','source_record_key',gen_random_uuid()::text));
 denied:=false;begin perform loxada_dw.apply_event(loxada_dw.stage_event(sid,bad));exception when raise_exception then if sqlerrm='count recovery outside original loss scope' then denied:=true;else raise;end if;end;if not denied then raise exception 'excess recovery allowed';end if;
 mk:=gen_random_uuid()::text;
 bad:=rec||jsonb_build_object('event_id',gen_random_uuid()::text,'entity_id',mk,'effect_key','stock:'||mk,'payload',(rec->'payload')||jsonb_build_object('sku_id',gen_random_uuid()::text,'source_record_key',gen_random_uuid()::text));
 denied:=false;begin perform loxada_dw.apply_event(loxada_dw.stage_event(sid,bad));exception when raise_exception then if sqlerrm='count recovery outside original loss scope' then denied:=true;else raise;end if;end;if not denied then raise exception 'wrong SKU allowed';end if;
 mk:=gen_random_uuid()::text;
 rec:=rec||jsonb_build_object('event_id',gen_random_uuid()::text,'entity_id',mk,'effect_key','stock:'||mk,'payload',(rec->'payload')||jsonb_build_object('quantity','2','source_record_key',gen_random_uuid()::text));
 rk:=loxada_dw.stage_event(sid,rec);perform loxada_dw.apply_event(rk);
 q:=jsonb_build_object('measure','stock_count_loss','row','sku','column','none','sku',sk,'start',d,'end',d);
 v:=loxada_dw.query_merchandise(q);if v->'cells'->0->>'value' is distinct from '3' then raise exception 'gross loss mismatch %',v;end if;
 v:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','stock_count_recovered'));if v->'cells'->0->>'value' is distinct from '3' then raise exception 'recovered count mismatch %',v;end if;
 v:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','stock_net'));if v->'cells'->0->>'value' is distinct from '0' then raise exception 'net movement mismatch %',v;end if;
 v:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','stock_recovered'));if jsonb_array_length(v->'cells')<>0 then raise exception 'customer delivery recovery conflated';end if;
end $test$;
select 'passed: count recovery dependency deferral, original SKU and quantity cap, replay, distinct gross loss and recovery OLAP' result;
rollback;