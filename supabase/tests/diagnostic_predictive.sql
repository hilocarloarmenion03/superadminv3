begin;
do $$
declare sid bigint;st date;en date;stamp text;sku text:=gen_random_uuid()::text;cust text:=gen_random_uuid()::text;oid text;line_key text;ship_key text;offer_key text:=gen_random_uuid()::text;base jsonb;e jsonb;i int;qty text;fp text;rev uuid:=gen_random_uuid();m jsonb;q jsonb;res jsonb;
begin
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled;
 st:=date_trunc('week',(clock_timestamp() at time zone 'Asia/Manila')::date)::date-112;en:=st+111;
 for i in 0..15 loop
 stamp:=to_char(((st+i*7)::timestamp+interval '12 hours') at time zone 'Asia/Manila' at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"');
 oid:=gen_random_uuid()::text;line_key:=gen_random_uuid()::text;ship_key:=gen_random_uuid()::text;qty:='10';
 base:=jsonb_build_object('contract_version',1,'schema_version',1,'source_namespace','merch-v3-classroom','environment','classroom','department','merchandise','entity_version',1,'occurred_at',stamp,'recorded_at',stamp);
 e:=base||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','order.line.accepted','entity_type','order_line','entity_id',line_key,'effect_key','accept:'||line_key,'payload',jsonb_build_object('currency','PHP','customer_key',cust,'net_minor','100000','offer_version_id',offer_key,'order_id',oid,'quantity',qty,'sku_id',sku,'unit','each'));
 perform loxada_dw.apply_event(loxada_dw.stage_event(sid,e));
 e:=base||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','sale.line.fulfilled','entity_type','fulfillment_line','entity_id',ship_key,'effect_key','fulfill:'||ship_key,'payload',jsonb_build_object('currency','PHP','net_minor','100000','order_line_id',line_key,'quantity',qty,'shipment_line_id',ship_key,'unit','each'));
 perform loxada_dw.apply_event(loxada_dw.stage_event(sid,e));
 end loop;
 select encode(sha256(convert_to(string_agg(event_id||':'||event_type||':'||encode(sha256(convert_to((envelope->'payload')::text,'UTF8')),'hex')||':'||(envelope->>'occurred_at')||':'||(envelope->>'recorded_at'),E'\n' order by event_id),'UTF8')),'hex') into fp from loxada_dw.inbox where source_id=sid and ((envelope->>'occurred_at')::timestamptz at time zone 'Asia/Manila')::date between st and en;
 m:=jsonb_build_object('revision_id',rev,'start',st,'end_exclusive',en+1,'captured_at',clock_timestamp(),'event_count',32,'fingerprint',fp);
 if loxada_link.receive_period_revision('merch-v3-classroom',m)->>'status'<>'accepted' then raise exception 'fixture revision';end if;
 q:=jsonb_build_object('analysis','predictive','start',st,'end',en,'sku',sku,'revision_id',rev);
 res:=loxada_dw.query_merchandise(q);
 if (res->'details'->>'forecast_units')::numeric<>10 or (res->'details'->>'selected_mae')::numeric<>0 or jsonb_array_length(res->'cells')<>16 then raise exception 'forecast baseline: %',res;end if;
 res:=loxada_dw.query_merchandise(q||jsonb_build_object('analysis','diagnostic'));
 if not exists(select 1 from jsonb_array_elements(res->'cells') c where c->>'row'='Delivered units' and c->>'column'='Earlier' and c->>'value'='80') or not exists(select 1 from jsonb_array_elements(res->'cells') c where c->>'row'='Delivered units' and c->>'column'='Change' and c->>'value'='0') then raise exception 'comparison mismatch: %',res;end if;
end$$;
select 'passed: reconciled 16-week forecast, chronological holdout and equivalent-period diagnostic comparison' result;
rollback;