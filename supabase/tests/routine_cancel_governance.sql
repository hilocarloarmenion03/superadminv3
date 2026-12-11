begin;
do $$
declare a uuid;ta uuid;pol uuid:=gen_random_uuid();order_key uuid:=gen_random_uuid();stamp timestamptz:=clock_timestamp();p loxada_hq.routine_cancel_policy;j loxada_link.job;v jsonb;denied boolean:=false;args jsonb;
begin
 select id into strict a from loxada_hq.account where active and role='executive';
 select id into strict ta from loxada_hq.account where active and role='technical_administrator';
 args:=jsonb_build_object('key',pol,'window_minutes',60,'per_order_minor','30000','limit_minor','30000','public_terms','Rollback-only policy fixture','evidence','Rollback-only evidence fixture','expires_at',stamp+interval '1 day');
 begin perform loxada_hq.manage_routine_cancel(ta,'publish_routine_cancel',args);exception when insufficient_privilege then denied:=true;end;
 if not denied then raise exception 'technical approval allowed';end if;
 if loxada_hq.manage_routine_cancel(a,'publish_routine_cancel',args)<>pol or loxada_hq.manage_routine_cancel(a,'publish_routine_cancel',args)<>pol then raise exception 'publication replay';end if;
 select * into strict p from loxada_hq.routine_cancel_policy where id=pol;
 select * into strict j from loxada_link.job where operation='refund.routine_policy' and effect_key=pol::text;
 denied:=false;begin perform loxada_link.on_result(j,jsonb_build_object('status','accepted','policy_id',pol,'approval_hash',repeat('b',64)));exception when raise_exception then denied:=true;end;
 if not denied then raise exception 'changed ack accepted';end if;
 perform loxada_link.on_result(j,jsonb_build_object('status','accepted','policy_id',pol,'approval_hash',p.approval_hash));
 if not exists(select 1 from loxada_hq.routine_cancel_policy where id=pol and acknowledged_at is not null) then raise exception 'ack missing';end if;
 v:=jsonb_build_object('policy_id',pol,'order_id',order_key,'amount_minor','30000','currency','PHP','approval_hash',p.approval_hash,'used_at',clock_timestamp());
 perform loxada_link.receive_routine_cancel_usage('merch-v3-classroom',v);
 perform loxada_link.receive_routine_cancel_usage('merch-v3-classroom',v);
 if (select count(*) from loxada_hq.routine_cancel_usage where policy_id=pol)<>1 then raise exception 'usage replay';end if;
 denied:=false;begin perform loxada_link.receive_routine_cancel_usage('merch-v3-classroom',v||jsonb_build_object('order_id',gen_random_uuid()));exception when raise_exception then denied:=true;end;
 if not denied then raise exception 'cap exceeded';end if;
 perform loxada_hq.manage_routine_cancel(a,'revoke_routine_cancel',jsonb_build_object('id',pol,'evidence','Rollback revocation'));
 select * into strict j from loxada_link.job where operation='refund.revoke_routine_policy' and effect_key=pol::text;
 perform loxada_link.on_result(j,jsonb_build_object('status','accepted')||j.payload);
 if not exists(select 1 from loxada_hq.routine_cancel_policy where id=pol and revocation_ack_at is not null) then raise exception 'revocation acknowledgement missing';end if;
end$$;
select 'passed: Executive-only policy, exact acknowledgement, usage replay, cumulative cap and revocation acknowledgement' result;
rollback;