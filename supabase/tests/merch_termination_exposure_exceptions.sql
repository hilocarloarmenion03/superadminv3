-- Rollback-only local handlers; no real Executive approval or signed network exchange.
begin;
do $test$
declare a uuid;ta uuid;b uuid:=gen_random_uuid();sup uuid:=gen_random_uuid();sku uuid:=gen_random_uuid();c uuid:=gen_random_uuid();i uuid;h uuid;q jsonb;p jsonb;k uuid:=gen_random_uuid();resp jsonb;hash text;decision jsonb;outcome jsonb;denied boolean;new_i uuid;new_h uuid;sid bigint;common jsonb;event jsonb;pk text;stamp timestamptz:=clock_timestamp();expiry timestamptz:=clock_timestamp()+interval '1 hour';
begin
 select id into strict a from loxada_hq.account where active and role='executive';
 select id into strict ta from loxada_hq.account where active and role='technical_administrator';
 insert into loxada_hq.budget(id,department,label,currency,limit_minor,approved_by,valid_from,valid_to) values(b,'merchandise','Rollback termination','PHP',1000000,a,now()-interval '1 day',now()+interval '1 day');
 q:=jsonb_build_object('intent_id',gen_random_uuid(),'version',1,'supplier_id',sup,'sku_id',sku,'quantity','100','unit_cost_minor','10000','currency','PHP','evidence_hash',repeat('b',64));
 i:=(loxada_link.receive_intent('merch-v3-classroom',q)->>'hq_intent_id')::uuid;
 h:=loxada_hq.reserve_procurement(a,b,i,'rollback:'||i,expiry);
 perform loxada_hq.reconcile_terminal(h,'merch-v3-classroom',(q->>'intent_id')::uuid,1,q->>'evidence_hash',gen_random_uuid()::text,'bound',c,clock_timestamp());
 p:=jsonb_build_object('request_id',k,'hold_id',h,'commitment_id',c,'accepted_quantity','70','earned_minor','700000','reason','Rollback termination of 30 units','supplier_acceptance','Rollback mutual acceptance','original_evidence_hash',repeat('b',64),'no_additional_compensation',true);
 denied:=false;begin perform loxada_link.receive_merch_termination('anime-v3-classroom',p);exception when raise_exception then denied:=true;end;if not denied then raise exception 'wrong peer accepted';end if;
 denied:=false;begin perform loxada_link.receive_merch_termination('merch-v3-classroom',p||jsonb_build_object('earned_minor','699999'));exception when raise_exception then if sqlerrm='termination outside exact original scope' then denied:=true;else raise;end if;end;if not denied then raise exception 'wrong earned amount accepted';end if;
 resp:=loxada_link.receive_merch_termination('merch-v3-classroom',p);hash:=resp->>'request_hash';
 if resp is distinct from loxada_link.receive_merch_termination('merch-v3-classroom',p) then raise exception 'request replay';end if;
 denied:=false;begin perform loxada_hq.decide_merch_termination(ta,'approve_termination',jsonb_build_object('id',k,'evidence_hash',hash,'evidence','Rollback test','expires_at',expiry));exception when insufficient_privilege then denied:=true;end;if not denied then raise exception 'TA approved';end if;
 perform loxada_hq.decide_merch_termination(a,'approve_termination',jsonb_build_object('id',k,'evidence_hash',hash,'evidence','Rollback exact executive scope','expires_at',expiry));
 select payload into strict decision from loxada_link.job where operation='authority.termination_decision' and effect_key=k::text;
 if (select available_minor from loxada_hq.budget_exposure where id=b)<>0 then raise exception 'released before verified outcome';end if;
 outcome:=jsonb_build_object('status','accepted','request_id',k,'request_hash',hash,'outcome','terminated','outcome_at',clock_timestamp());
 outcome:=outcome||jsonb_build_object('outcome','stale');
 perform loxada_hq.record_merch_termination_outcome(decision,outcome);
 perform loxada_hq.record_merch_termination_outcome(decision,outcome);
 if exists(select 1 from loxada_hq.merch_exposure_release where hold_id=h) or (select available_minor from loxada_hq.budget_exposure where id=b)<>0 then raise exception 'stale termination released exposure';end if;
 k:=gen_random_uuid();p:=p||jsonb_build_object('request_id',k);
 resp:=loxada_link.receive_merch_termination('merch-v3-classroom',p);hash:=resp->>'request_hash';
 perform loxada_hq.decide_merch_termination(a,'decline_termination',jsonb_build_object('id',k,'evidence_hash',hash,'evidence','Rollback decline','expires_at',expiry));
 select payload into strict decision from loxada_link.job where operation='authority.termination_decision' and effect_key=k::text;
 outcome:=jsonb_build_object('status','accepted','request_id',k,'request_hash',hash,'outcome','declined','outcome_at',clock_timestamp());
 perform loxada_hq.record_merch_termination_outcome(decision,outcome);
 if exists(select 1 from loxada_hq.merch_exposure_release where hold_id=h) or (select available_minor from loxada_hq.budget_exposure where id=b)<>0 then raise exception 'declined termination released exposure';end if;
end $test$;
select 'passed: stale and declined termination outcomes preserve full original budget exposure' result;
rollback;