begin;
do $$
declare sid bigint; eid uuid:=gen_random_uuid(); bid uuid:=gen_random_uuid(); entity uuid:=gen_random_uuid(); ev jsonb;payload jsonb;manifest jsonb; stamp text;result jsonb; conflict boolean:=false;
begin
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled;
 stamp:=to_char(clock_timestamp() at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"');
 payload:=jsonb_build_object('currency','PHP','movement_kind','receipt','quantity','5','sku_id',gen_random_uuid()::text,'source_record_key',gen_random_uuid()::text,'unit','each');
 ev:=jsonb_build_object('contract_version',1,'schema_version',1,'source_namespace','merch-v3-classroom','environment','classroom','department','merchandise','event_id',eid,'event_type','stock.movement.recorded','entity_type','stock_movement','entity_id',entity,'entity_version',1,'effect_key','stock:'||entity,'occurred_at',stamp,'recorded_at',stamp,'payload',payload);
 manifest:=jsonb_build_object('batch_id',bid,'captured_at',clock_timestamp(),'members',jsonb_build_array(jsonb_build_object('event_id',eid,'event_type','stock.movement.recorded','payload_hash',encode(sha256(convert_to(payload::text,'UTF8')),'hex'))));
 result:=loxada_link.receive_merch_manifest('merch-v3-classroom',manifest);
 if result->>'status'<>'staged' or result->>'missing'<>'1' then raise exception 'missing event not detected';end if;
 perform loxada_dw.stage_event(sid,ev);
 if loxada_link.receive_merch_manifest('merch-v3-classroom',manifest)->>'status'<>'staged' then raise exception 'unapplied event accepted';end if;
 perform loxada_dw.apply_event((select id from loxada_dw.inbox where source_id=sid and event_id=eid::text));
 result:=loxada_link.receive_merch_manifest('merch-v3-classroom',manifest);
 if result->>'status'<>'accepted' or result is distinct from loxada_link.receive_merch_manifest('merch-v3-classroom',manifest) then raise exception 'reconciliation/replay failed';end if;
 begin perform loxada_link.receive_merch_manifest('merch-v3-classroom',manifest||jsonb_build_object('captured_at',clock_timestamp()+interval '1 second'));exception when raise_exception then conflict:=true;end;
 if not conflict then raise exception 'changed manifest accepted';end if;
end$$;
select 'passed: missing, staged, applied, identical replay and conflicting manifest' result;
rollback;