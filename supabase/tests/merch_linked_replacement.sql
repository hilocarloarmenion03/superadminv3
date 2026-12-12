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
 q:=q||jsonb_build_object('intent_id',gen_random_uuid(),'quantity','25','unit_cost_minor','11000','predecessor_termination_id',k::text);
 if loxada_link.receive_intent('merch-v3-classroom',q)->>'status' is distinct from 'staged' or exists(select 1 from loxada_hq.procurement_intent where source_intent_id=(q->>'intent_id')::uuid) then raise exception 'premature replacement not deferred';end if;
 outcome:=jsonb_build_object('status','accepted','request_id',k,'request_hash',hash,'outcome','terminated','outcome_at',clock_timestamp());
 denied:=false;begin perform loxada_hq.record_merch_termination_outcome(decision||jsonb_build_object('evidence','Changed evidence'),outcome);exception when raise_exception then denied:=true;end;if not denied then raise exception 'changed decision accepted';end if;
 perform loxada_hq.record_merch_termination_outcome(decision,outcome);
 perform loxada_hq.record_merch_termination_outcome(decision,outcome);
 if not exists(select 1 from loxada_hq.merch_termination_request r where r.id=k and r.outcome='terminated') or (select bound_minor from loxada_hq.budget_exposure where id=b)<>700000 or (select available_minor from loxada_hq.budget_exposure where id=b)<>300000 or (select original_bound_minor from loxada_hq.budget_exposure where id=b)<>1000000 or (select amount_minor from loxada_hq.authority_hold where id=h)<>1000000 or (select count(*) from loxada_hq.merch_exposure_release where hold_id=h and released_minor=300000 and surviving_minor=700000)<>1 then raise exception 'exact exposure mismatch';end if;

 denied:=false;begin perform loxada_link.receive_intent('merch-v3-classroom',q||jsonb_build_object('predecessor_termination_id',gen_random_uuid()::text));exception when raise_exception then denied:=true;end;if not denied then raise exception 'unknown predecessor accepted';end if;
 denied:=false;begin perform loxada_link.receive_intent('merch-v3-classroom',q||jsonb_build_object('supplier_id',gen_random_uuid()));exception when raise_exception then denied:=true;end;if not denied then raise exception 'different supplier accepted';end if;
 new_i:=(loxada_link.receive_intent('merch-v3-classroom',q)->>'hq_intent_id')::uuid;
 if loxada_hq.try_standing_procurement(new_i) is not null then raise exception 'automatic replacement authority';end if;
 if new_i is distinct from (loxada_link.receive_intent('merch-v3-classroom',q)->>'hq_intent_id')::uuid then raise exception 'replacement replay mismatch';end if;
 denied:=false;begin perform loxada_link.receive_intent('merch-v3-classroom',q-'predecessor_termination_id');exception when raise_exception then denied:=true;end;if not denied then raise exception 'changed predecessor accepted';end if;
 new_h:=loxada_hq.reserve_procurement(a,b,new_i,'rollback:'||new_i,expiry);
 if (select available_minor from loxada_hq.budget_exposure where id=b)<>25000 then raise exception 'replacement exposure incorrect';end if;
 q:=q||jsonb_build_object('intent_id',gen_random_uuid(),'quantity','1');
 new_i:=(loxada_link.receive_intent('merch-v3-classroom',q)->>'hq_intent_id')::uuid;
 denied:=false;begin perform loxada_hq.reserve_procurement(a,b,new_i,'rollback:'||new_i,expiry);exception when raise_exception then if sqlerrm='replacement already under authority' then denied:=true;else raise;end if;end;if not denied then raise exception 'duplicate replacement authority accepted';end if;
end $test$;
select 'passed: reconciled predecessor, changed price/quantity, fresh authority, dependency deferral, exact replay and duplicate replacement denial' result;
rollback;