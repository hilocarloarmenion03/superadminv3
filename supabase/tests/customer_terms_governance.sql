begin;
do $$
declare a uuid;ta uuid;k uuid:=gen_random_uuid();k2 uuid:=gen_random_uuid();p jsonb;j loxada_link.job;denied boolean;
begin
 select id into strict a from loxada_hq.account where role='executive' and active;
 select id into strict ta from loxada_hq.account where role='technical_administrator' and active;
 p:=jsonb_build_object('key',k,'sections',jsonb_build_object('cancellation','Rollback cancellation','returns','Rollback returns','replacements','Rollback replacement','refunds','Rollback refunds','delivery','Rollback delivery','warranty','Rollback warranty'),'routine_cancel_window',60,'sales_allowed',true,'evidence','Rollback approval evidence');
 denied:=false;begin perform loxada_hq.publish_customer_terms(ta,p);exception when insufficient_privilege then denied:=true;end;if not denied then raise exception 'technical admin allowed';end if;
 if loxada_hq.publish_customer_terms(a,p)<>k or loxada_hq.publish_customer_terms(a,p)<>k then raise exception 'publication replay';end if;
 select * into strict j from loxada_link.job where operation='customer.terms' and effect_key=k::text;
 denied:=false;begin perform loxada_hq.publish_customer_terms(a,p||jsonb_build_object('key',k2));exception when raise_exception then denied:=true;end;if not denied then raise exception 'unacknowledged revision bypass';end if;
 denied:=false;begin perform loxada_link.on_result(j,jsonb_build_object('status','accepted','terms_id',k,'revision',1,'terms_hash',repeat('a',64)));exception when raise_exception then denied:=true;end;if not denied then raise exception 'bad acknowledgement accepted';end if;
 perform loxada_link.on_result(j,jsonb_build_object('status','accepted','terms_id',k,'revision',1,'terms_hash',j.payload->>'terms_hash'));
 perform loxada_hq.publish_customer_terms(a,p||jsonb_build_object('key',k2,'sales_allowed',false));
 if not exists(select 1 from loxada_hq.customer_terms where id=k and sales_allowed and revision=1 and acknowledged_at is not null) or not exists(select 1 from loxada_hq.customer_terms where id=k2 and not sales_allowed and revision=2) then raise exception 'terms version history';end if;
end$$;
select 'passed: Executive-only approved terms publication, replay, signed receipt scope and immutable revision' result;
rollback;