begin;
do $$
declare sid bigint; a uuid; b uuid:=gen_random_uuid();sup uuid:=gen_random_uuid();sku uuid:=gen_random_uuid();c uuid:=gen_random_uuid();ak text:=gen_random_uuid()::text;pk text;bk text;stamp timestamptz:=clock_timestamp();q jsonb;intent uuid;h uuid;common jsonb;e jsonb;k bigint;d date;gross bigint;applied bigint;cash bigint;v jsonb;denied boolean;adv_event bigint;rc text;mk text;before_qty bigint:=0;receipt_qty bigint;pay_event bigint;grant_job uuid;bad jsonb;bad_key text;credit bigint;credit_note text;credit_hash text:=repeat('c',64);
begin
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled;
 select id into strict a from loxada_hq.account where active and role='executive';
 -- Isolated rollback-only authority fixture, no actual Executive approval or live peer exchange.
 insert into loxada_hq.budget(id,department,label,currency,limit_minor,approved_by,valid_from,valid_to) values(b,'merchandise','Rollback advance cap','PHP',120001,a,stamp-interval '1 day',stamp+interval '2 days');
 q:=jsonb_build_object('intent_id',gen_random_uuid(),'version',1,'supplier_id',sup,'sku_id',sku,'quantity','12','unit_cost_minor',null::text,'fixed_fee_minor','120001','advance_minor','60000','credit_limit_minor','25000','credit_terms_hash',credit_hash,'currency','PHP','evidence_hash',repeat('b',64));
 intent:=(loxada_link.receive_intent('merch-v3-classroom',q)->>'hq_intent_id')::uuid;
 denied:=false;begin perform loxada_link.receive_intent('merch-v3-classroom',q||jsonb_build_object('fixed_fee_minor','120002'));exception when raise_exception then denied:=true;end;if not denied then raise exception 'fixed total intent replay conflict missed';end if;
 denied:=false;begin perform loxada_link.receive_intent('merch-v3-classroom',q||jsonb_build_object('unit_cost_minor','10000'));exception when raise_exception then denied:=true;end;if not denied then raise exception 'mixed unit and fixed compensation accepted';end if;
 denied:=false;begin perform loxada_link.receive_intent('merch-v3-classroom',q||jsonb_build_object('credit_limit_minor','25001'));exception when raise_exception then denied:=true;end;if not denied then raise exception 'credit ceiling replay conflict missed';end if;
 h:=loxada_hq.reserve_procurement(a,b,intent,'rollback-advance-'||intent,clock_timestamp()+interval '1 day');
 grant_job:=loxada_link.queue_grant(h);if not exists(select 1 from loxada_link.job where id=grant_job and payload->>'fixed_fee_minor'='120001' and payload->'unit_cost_minor'='null'::jsonb and payload->>'amount_minor'='120001' and payload->>'credit_limit_minor'='25000' and payload->>'credit_terms_hash'=credit_hash) then raise exception 'exact fixed fee grant missing';end if;
 perform loxada_hq.reconcile_terminal(h,'merch-v3-classroom',(q->>'intent_id')::uuid,1,q->>'evidence_hash',gen_random_uuid()::text,'bound',c,clock_timestamp());
 if not exists(select 1 from loxada_hq.authority_hold where id=h and amount_minor=120001 and state='bound') then raise exception 'advance inflated authority';end if;
 stamp:=clock_timestamp()+interval '1 second';d:=(stamp at time zone 'Asia/Manila')::date;
 common:=jsonb_build_object('contract_version',1,'schema_version',1,'source_namespace','merch-v3-classroom','environment','classroom','department','merchandise','entity_version',1,'occurred_at',to_char(stamp at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"'),'recorded_at',to_char(stamp at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"'));
 e:=common||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','supplier.advance.confirmed','entity_type','supplier_advance','entity_id',ak,'effect_key','supplier-advance:'||ak,'payload',jsonb_build_object('amount_minor','60000','commitment_key',c::text,'currency','PHP','provider_effect_key','supplier-advance:'||ak,'supplier_key',sup::text));
 adv_event:=loxada_dw.stage_event(sid,e);perform loxada_dw.apply_event(adv_event);if loxada_dw.apply_event(adv_event) then raise exception 'duplicate advance';end if;
 for gross,applied,cash,credit in select * from (values(40000::bigint,30000::bigint,0::bigint,10000::bigint),(80001,30000,35001,15000))x loop
 pk:=gen_random_uuid()::text;bk:=gen_random_uuid()::text;credit_note:=gen_random_uuid()::text;rc:=gen_random_uuid()::text;mk:=gen_random_uuid()::text;receipt_qty:=case when before_qty=0 then 4 else 8 end;
 e:=common||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','supplier.payable.recognized','entity_type','supplier_payable','entity_id',pk,'effect_key','payable:'||pk,'payload',jsonb_build_object('amount_minor',gross::text,'commitment_key',c::text,'currency','PHP','due_on',(d+15)::text,'receipt_key',rc,'supplier_key',sup::text,'fixed_fee_minor','120001','accepted_before',before_qty::text,'accepted_quantity',receipt_qty::text));
 pay_event:=loxada_dw.stage_event(sid,e);
 denied:=false;begin perform loxada_dw.apply_event(pay_event);exception when sqlstate '55000' then denied:=true;end;if not denied then raise exception 'fixed fee payable accepted before receipt';end if;
 perform loxada_dw.apply_event(loxada_dw.stage_event(sid,common||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','stock.movement.recorded','entity_type','stock_movement','entity_id',mk,'effect_key','stock:'||mk,'payload',jsonb_build_object('currency','PHP','movement_kind','receipt','quantity',receipt_qty::text,'sku_id',sku::text,'source_record_key',rc,'unit','each'))));
 perform loxada_dw.apply_event(pay_event);if loxada_dw.apply_event(pay_event) then raise exception 'duplicate payable';end if;
 bad_key:=gen_random_uuid()::text;bad:=e||jsonb_build_object('event_id',gen_random_uuid()::text,'entity_id',bad_key,'effect_key','payable:'||bad_key,'payload',(e->'payload')||jsonb_build_object('amount_minor',(gross+1)::text));
 denied:=false;begin perform loxada_dw.apply_event(loxada_dw.stage_event(sid,bad));exception when raise_exception then denied:=true;end;if not denied then raise exception 'invalid allocation accepted';end if;
 bad_key:=gen_random_uuid()::text;bad:=e||jsonb_build_object('event_id',gen_random_uuid()::text,'entity_id',bad_key,'effect_key','payable:'||bad_key);
 denied:=false;begin perform loxada_dw.apply_event(loxada_dw.stage_event(sid,bad));exception when raise_exception then denied:=true;end;if not denied then raise exception 'overlapping allocation accepted';end if;
 before_qty:=before_qty+receipt_qty;
 e:=common||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','supplier.balance.closed','entity_type','supplier_balance','entity_id',bk,'effect_key','supplier-balance:'||bk,'payload',jsonb_build_object('advance_key',ak,'advance_minor',applied::text,'cash_minor',cash::text,'credit_minor',credit::text,'credit_note_key',credit_note,'credit_terms_hash',credit_hash,'currency','PHP','gross_minor',gross::text,'payable_key',pk,'provider_effect_key',case when cash=0 then 'none' else 'supplier-balance:'||pk end,'supplier_key',sup::text));
 bad_key:=gen_random_uuid()::text;bad:=e||jsonb_build_object('event_id',gen_random_uuid()::text,'entity_id',bad_key,'effect_key','supplier-balance:'||bad_key,'payload',(e->'payload')||jsonb_build_object('credit_terms_hash',repeat('d',64)));
 denied:=false;begin perform loxada_dw.apply_event(loxada_dw.stage_event(sid,bad));exception when raise_exception then denied:=true;end;if not denied then raise exception 'wrong credit terms accepted';end if;
 if receipt_qty=8 then
 bad_key:=gen_random_uuid()::text;bad:=e||jsonb_build_object('event_id',gen_random_uuid()::text,'entity_id',bad_key,'effect_key','supplier-balance:'||bad_key,'payload',(e->'payload')||jsonb_build_object('credit_minor','15001','cash_minor','35000'));
 denied:=false;begin perform loxada_dw.apply_event(loxada_dw.stage_event(sid,bad));exception when raise_exception then denied:=true;end;if not denied then raise exception 'credit cap exceeded';end if;
 end if;
 k:=loxada_dw.stage_event(sid,e);perform loxada_dw.apply_event(k);if loxada_dw.apply_event(k) then raise exception 'duplicate balance';end if;
 end loop;
 q:=jsonb_build_object('measure','supplier_cash_paid_minor','row','supplier','column','none','supplier',sup::text,'start',d,'end',d);
 v:=loxada_dw.query_merchandise(q);if v->'cells'->0->>'value'<>'95001' then raise exception 'cash double count: %',v;end if;
 v:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','supplier_payable_minor'));if v->'cells'->0->>'value'<>'120001' then raise exception 'gross payable';end if;
 v:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','supplier_advance_applied_minor'));if v->'cells'->0->>'value'<>'60000' then raise exception 'offset';end if;
 v:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','supplier_settled_minor'));if v->'cells'->0->>'value'<>'35001' then raise exception 'residual';end if;
 v:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','supplier_credit_applied_minor'));if v->'cells'->0->>'value'<>'25000' then raise exception 'credit measure mismatch: %',v;end if;
 if exists(select 1 from loxada_dw.fact_supplier_balance where cash_minor=0 and provider_effect_key is not null) then raise exception 'fictional cash';end if;
end$$;
select 'passed: exact credit authority, credit hash and cap denial, distinct credit/advance/cash warehouse OLAP conservation' result;
rollback;