begin;
do $$
declare sid bigint;d date:=(clock_timestamp() at time zone 'Asia/Manila')::date-10;stamp text;common jsonb;e jsonb;sup text;pay text;q jsonb;v jsonb;i integer;rev uuid:=gen_random_uuid();n int;fp text;
begin
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled;
 stamp:=to_char(((d::timestamp+interval '12 hours') at time zone 'Asia/Manila') at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"');
 common:=jsonb_build_object('contract_version',1,'schema_version',1,'source_namespace','merch-v3-classroom','environment','classroom','department','merchandise','entity_version',1,'occurred_at',stamp,'recorded_at',stamp);
 for i in 1..2 loop
 sup:=gen_random_uuid()::text;pay:=gen_random_uuid()::text;
 e:=common||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','supplier.payable.recognized','entity_type','supplier_payable','entity_id',pay,'effect_key','payable:'||pay,'payload',jsonb_build_object('amount_minor',(i*10000)::text,'commitment_key',gen_random_uuid()::text,'currency','PHP','due_on',d+15,'receipt_key',gen_random_uuid()::text,'supplier_key',sup));
 perform loxada_dw.apply_event(loxada_dw.stage_event(sid,e));
 if i=2 then
 e:=common||jsonb_build_object('event_id',gen_random_uuid()::text,'event_type','supplier.settlement.confirmed','entity_type','supplier_settlement','entity_id',gen_random_uuid()::text,'effect_key','settlement:'||gen_random_uuid(),'payload',jsonb_build_object('amount_minor','20000','currency','PHP','payable_key',pay,'provider_effect_key',gen_random_uuid()::text,'supplier_key',sup));
 perform loxada_dw.apply_event(loxada_dw.stage_event(sid,e));
 end if;
 end loop;
 select count(*),encode(sha256(convert_to(coalesce(string_agg(event_id||':'||event_type||':'||encode(sha256(convert_to((envelope->'payload')::text,'UTF8')),'hex')||':'||(envelope->>'occurred_at')||':'||(envelope->>'recorded_at'),E'\n' order by event_id),''),'UTF8')),'hex') into n,fp from loxada_dw.inbox where source_id=sid and ((envelope->>'occurred_at')::timestamptz at time zone 'Asia/Manila')::date=d;
 if loxada_link.receive_period_revision('merch-v3-classroom',jsonb_build_object('revision_id',rev,'start',d,'end_exclusive',d+1,'captured_at',clock_timestamp(),'event_count',n,'fingerprint',fp))->>'status'<>'accepted' then raise exception 'revision not sealed';end if;
 q:=jsonb_build_object('measure','supplier_payable_minor','row','supplier','column','none','start',d,'end',d,'rank','top','n',1,'revision_id',rev);
 v:=loxada_dw.query_merchandise(q);
 if v->>'coverage'<>'reconciled_snapshot' or v->'cells'->0->>'value' is distinct from '20000' or v->'cells'->0->>'row' is distinct from sup or jsonb_array_length(v->'cells')<>1 then raise exception 'rank mismatch %',v;end if;
 v:=loxada_dw.query_merchandise(q||jsonb_build_object('rank','none','column','day','supplier',sup));
 if v->'cells'->0->>'value' is distinct from '20000' or v->'cells'->0->>'column' is distinct from d::text then raise exception 'slice/pivot mismatch';end if;
 v:=loxada_dw.query_merchandise(q||jsonb_build_object('measure','supplier_settled_minor','row','none','rank','none'));
 if v->'cells'->0->>'value' is distinct from '20000' then raise exception 'settled total mismatch';end if;
end$$;
select 'passed: sealed supplier payable and settlement OLAP, supplier rank, slice and pivot' result;
rollback;