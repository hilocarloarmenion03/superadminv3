begin;
do $$
declare ex record;tech record;deleg uuid:=gen_random_uuid();staff uuid:=gen_random_uuid();prop uuid:=gen_random_uuid();grant_id uuid:=gen_random_uuid();h text:=repeat('a',64);expiry timestamptz:=now()+interval '1 day';p jsonb;blocked boolean:=false;
begin
 select ac.auth_id,ss.id sid into strict ex from loxada_hq.account ac join lateral(select id from auth.sessions where user_id=ac.auth_id and created_at>=ac.session_valid_after and (not_after is null or not_after>now()) order by created_at desc limit 1) ss on true where ac.role='executive';
 select ac.auth_id,ss.id sid into strict tech from loxada_hq.account ac join lateral(select id from auth.sessions where user_id=ac.auth_id and created_at>=ac.session_valid_after and (not_after is null or not_after>now()) order by created_at desc limit 1) ss on true where ac.role='technical_administrator';
 perform set_config('request.jwt.claims',jsonb_build_object('sub',tech.auth_id,'session_id',tech.sid,'role','authenticated')::text,true);
 begin perform public.hq_refund_workspace();exception when insufficient_privilege then blocked:=true;end;
 if not blocked then raise exception 'technical role allowed';end if;
 perform set_config('request.jwt.claims',jsonb_build_object('sub',ex.auth_id,'session_id',ex.sid,'role','authenticated')::text,true);
 perform public.hq_refund_command('delegate_reviewer',jsonb_build_object('key',deleg,'staff',staff,'evidence','Rollback-only qualification fixture','expires_at',expiry+interval '1 day'));
 p:=jsonb_build_object('proposal_id',prop,'case_id',gen_random_uuid(),'line_id',gen_random_uuid(),'charge_id',gen_random_uuid(),'obligation_id',gen_random_uuid(),'amount_minor','12500','currency','PHP','evidence_hash',h,'proposer',gen_random_uuid(),'reviewer',staff,'delegation_id',deleg);
 p:=p||jsonb_build_object('proposal_evidence','Rollback-only case evidence','findings','Rollback-only review findings','return_id',null);
 p:=p||jsonb_build_object('proposal_hash',encode(sha256(convert_to(jsonb_build_object('case',(p->>'case_id')::uuid,'line',(p->>'line_id')::uuid,'return',null,'charge',(p->>'charge_id')::uuid,'obligation',(p->>'obligation_id')::uuid,'amount_minor',12500,'currency','PHP','evidence',p->>'proposal_evidence')::text,'UTF8')),'hex'));
 h:=encode(sha256(convert_to(jsonb_build_object('proposal_hash',p->>'proposal_hash','reviewer',staff,'delegation',deleg,'decision','recommend','findings',p->>'findings')::text,'UTF8')),'hex');
 p:=p||jsonb_build_object('evidence_hash',h);
 blocked:=false;begin perform loxada_link.receive_refund_request('merch-v3-classroom',p||jsonb_build_object('proposer',staff));exception when raise_exception then blocked:=true;end;
 if not blocked then raise exception 'self-review accepted';end if;
 blocked:=false;begin perform loxada_link.receive_refund_request('merch-v3-classroom',p||jsonb_build_object('findings','changed findings'));exception when raise_exception then blocked:=true;end;
 if not blocked then raise exception 'changed assessment accepted';end if;
 perform loxada_link.receive_refund_request('merch-v3-classroom',p);
 blocked:=false;begin perform public.hq_refund_command('authorize_refund',jsonb_build_object('key',grant_id,'id',prop,'amount_minor','12501','evidence_hash',h,'expires_at',expiry));exception when raise_exception then blocked:=true;end;
 if not blocked then raise exception 'changed amount accepted';end if;
 perform public.hq_refund_command('authorize_refund',jsonb_build_object('key',grant_id,'id',prop,'amount_minor','12500','evidence_hash',h,'expires_at',expiry));
 if public.hq_refund_command('authorize_refund',jsonb_build_object('key',grant_id,'id',prop,'amount_minor','12500','evidence_hash',h,'expires_at',expiry))<>grant_id then raise exception 'grant replay';end if;
 if not exists(select 1 from loxada_link.job where operation='refund.grant' and payload->>'authority_id'=grant_id::text) then raise exception 'grant job missing';end if;
end$$;
select 'passed: Executive-only authority, independent reviewer, exact amount, altered evidence rejection and idempotent grant enqueue' result;
rollback;