begin;
do $$
declare sid bigint;stamp text;d date;sku text:=gen_random_uuid()::text;eid text:=gen_random_uuid()::text;entity text:=gen_random_uuid()::text;rid uuid:=gen_random_uuid();e jsonb;payload jsonb;fp text;manifest jsonb;res jsonb;q jsonb;
begin
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled;
 d:=(clock_timestamp() at time zone 'Asia/Manila')::date-10;
 stamp:=to_char(((d::timestamp+interval '12 hours') at time zone 'Asia/Manila') at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"');
 payload:=jsonb_build_object('currency','PHP','movement_kind','receipt','quantity','5','sku_id',sku,'source_record_key',gen_random_uuid()::text,'unit','each');
 e:=jsonb_build_object('contract_version',1,'schema_version',1,'source_namespace','merch-v3-classroom','environment','classroom','department','merchandise','event_id',eid,'event_type','stock.movement.recorded','entity_type','stock_movement','entity_id',entity,'entity_version',1,'effect_key','stock:'||entity,'occurred_at',stamp,'recorded_at',stamp,'payload',payload);
 fp:=encode(sha256(convert_to(eid||':stock.movement.recorded:'||encode(sha256(convert_to(payload::text,'UTF8')),'hex')||':'||stamp||':'||stamp,'UTF8')),'hex');
 manifest:=jsonb_build_object('revision_id',rid,'start',d,'end_exclusive',d+1,'captured_at',clock_timestamp(),'event_count',1,'fingerprint',fp);
 if loxada_link.receive_period_revision('merch-v3-classroom',manifest)->>'status'<>'staged' then raise exception 'missing event accepted';end if;
 perform loxada_dw.apply_event(loxada_dw.stage_event(sid,e));
 if loxada_link.receive_period_revision('merch-v3-classroom',manifest)->>'status'<>'accepted' then raise exception 'snapshot not reconciled';end if;
 q:=jsonb_build_object('measure','stock_net','row','sku','column','none','start',d,'end',d,'sku',sku,'revision_id',rid);
 res:=loxada_dw.query_merchandise(q);
 if res->>'coverage'<>'reconciled_snapshot' or res->'cells'->0->>'value'<>'5' then raise exception 'sealed query mismatch: %',res;end if;
 eid:=gen_random_uuid()::text;entity:=gen_random_uuid()::text;
 e:=e||jsonb_build_object('event_id',eid,'entity_id',entity,'effect_key','stock:'||entity,'payload',payload||jsonb_build_object('quantity','7'));
 perform loxada_dw.apply_event(loxada_dw.stage_event(sid,e));
 if loxada_dw.query_merchandise(q)->'cells'->0->>'value'<>'5' then raise exception 'late fact modified sealed result';end if;
end$$;
select 'passed: missing event, full-period fingerprint reconciliation and late-fact-safe OLAP revision' result;
rollback;