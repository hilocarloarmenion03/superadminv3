begin;
do $$
declare actor uuid;auth_user uuid;sid uuid:=gen_random_uuid();exp timestamptz;
 reviewer uuid:=gen_random_uuid();delegation uuid:=gen_random_uuid();grant_id uuid:=gen_random_uuid();
 proposal uuid:=gen_random_uuid();proposal2 uuid:=gen_random_uuid();decline_id uuid:=gen_random_uuid();
 req jsonb;term_id uuid:=gen_random_uuid();term_key uuid:=gen_random_uuid();term_payload jsonb;term_evidence jsonb;
 budget_id uuid:=gen_random_uuid();intent_id uuid:=gen_random_uuid();supplier uuid:=gen_random_uuid();hold_id uuid;commit_id uuid:=gen_random_uuid();
 intent jsonb;line1 jsonb;line2 jsonb;decision_payload jsonb;job_row loxada_link.job;response jsonb;workspace jsonb;
begin
 select id,auth_id into strict actor,auth_user from loxada_hq.account where active and role='executive';
 insert into auth.sessions(id,user_id,created_at) values(sid,auth_user,clock_timestamp());
 perform set_config('request.jwt.claims',jsonb_build_object('sub',auth_user,'session_id',sid,'role','authenticated')::text,true);
 exp:=clock_timestamp()+interval '2 hours';

 -- Independent reviewer delegation is issued by HQ and durably queued to Anime.
 execute 'set local role authenticated';
 if public.hq_anime_exceptional_command('delegate_reviewer',jsonb_build_object(
  'key',delegation,'staff',reviewer,'evidence','Qualified independent refund reviewer; QA-only fixture','expires_at',exp))<>delegation then
  raise exception 'Reviewer delegation replay mismatch';end if;
 execute 'reset role';
 select * into strict job_row from loxada_link.job where peer='anime-v3-classroom' and operation='anime.refund.delegation' and effect_key=delegation::text;
 perform loxada_link.on_result(job_row,jsonb_build_object('status','accepted','delegation_id',delegation));

 -- A signed Anime refund request must match a current, independent HQ delegation.
 req:=jsonb_build_object('proposal_id',proposal,'case_id',gen_random_uuid(),'bill_id',gen_random_uuid(),
  'charge_id',gen_random_uuid(),'amount_minor','11999','currency','PHP','evidence_hash',repeat('a',64),
  'proposer',gen_random_uuid(),'reviewer',reviewer,'delegation_id',delegation);
 response:=loxada_link.dispatch('anime-v3-classroom','anime.refund.request',req);
 if response->>'status'<>'accepted' or response->>'proposal_id'<>proposal::text then raise exception 'Anime refund request not accepted';end if;
 execute 'set local role authenticated';
 if public.hq_anime_exceptional_command('authorize_refund',jsonb_build_object('key',grant_id,'id',proposal,
  'evidence_hash',repeat('a',64),'amount_minor','11999','expires_at',clock_timestamp()+interval '1 hour',
  'reason','QA exact-scope Executive approval'))<>proposal then raise exception 'Anime refund approval failed';end if;
 execute 'reset role';
 select * into strict job_row from loxada_link.job where peer='anime-v3-classroom' and operation='anime.refund.grant' and effect_key=grant_id::text;
 perform loxada_link.on_result(job_row,jsonb_build_object('status','accepted','authority_id',grant_id));
 response:=loxada_link.dispatch('anime-v3-classroom','anime.refund.terminal',jsonb_build_object(
  'authority_id',grant_id,'proposal_id',proposal,'evidence_hash',repeat('a',64),'amount_minor','11999',
  'currency','PHP','disposition','consumed','operation_id',gen_random_uuid()));
 if response->>'status'<>'accepted' or response->>'disposition'<>'consumed' then raise exception 'Anime refund terminal not accepted';end if;

 -- A separate exact refund request can be declined and the no-grant result is acknowledged.
 req:=jsonb_build_object('proposal_id',proposal2,'case_id',gen_random_uuid(),'bill_id',gen_random_uuid(),
  'charge_id',gen_random_uuid(),'amount_minor','2500','currency','PHP','evidence_hash',repeat('b',64),
  'proposer',gen_random_uuid(),'reviewer',reviewer,'delegation_id',delegation);
 perform loxada_link.dispatch('anime-v3-classroom','anime.refund.request',req);
 execute 'set local role authenticated';
 if public.hq_anime_exceptional_command('decline_refund',jsonb_build_object('key',decline_id,'id',proposal2,
  'evidence_hash',repeat('b',64),'amount_minor','2500','reason','QA decline after independent review'))<>proposal2 then
  raise exception 'Anime refund decline failed';end if;
 execute 'reset role';
 select * into strict job_row from loxada_link.job where peer='anime-v3-classroom' and operation='anime.refund.no_grant' and effect_key=decline_id::text;
 perform loxada_link.on_result(job_row,jsonb_build_object('status','accepted','proposal_id',proposal2,'decision_id',decline_id));

 -- Build a bounded, no-advance Anime commitment and verify exact line partition before HQ can approve termination.
 line1:=jsonb_build_object('work','QA work','season','1','episode','1','version','QA version','amount_minor','12000','territory','PH','rights_from','2026-01-01','rights_until','2099-01-01','delivery_due','2027-01-01');
 line2:=jsonb_set(line1,'{episode}','"2"');
 intent:=jsonb_build_object('intent_id',intent_id,'version',1,'supplier_id',supplier,'supplier_role','licensor',
  'amount_minor','24000','currency','PHP','evidence_hash',repeat('c',64),'quote_valid_until',clock_timestamp()+interval '1 hour',
  'method','per_accepted_episode','lines',jsonb_build_array(line1,line2),
  'payment_schedule',jsonb_build_object('trigger','each_accepted','advance_by_line',jsonb_build_array('0','0')));
 response:=loxada_link.dispatch('anime-v3-classroom','anime.authority.intent',intent);
 intent_id:=(response->>'hq_intent_id')::uuid;
 execute 'set local role authenticated';
 perform public.hq_anime_authority_command('create_budget',jsonb_build_object('key',budget_id,'label','QA Anime termination budget',
  'amount_minor','30000','valid_from',clock_timestamp()-interval '1 day','valid_to',clock_timestamp()+interval '1 day'));
 hold_id:=public.hq_anime_authority_command('authorize_intent',jsonb_build_object('key',gen_random_uuid(),'budget_id',budget_id,
  'id',intent_id,'version',1,'evidence_hash',repeat('c',64),'expires_at',clock_timestamp()+interval '30 minutes'));
 execute 'reset role';
 response:=loxada_link.dispatch('anime-v3-classroom','anime.authority.terminal',jsonb_build_object(
  'hold_id',hold_id,'intent_id',intent->>'intent_id','version',1,'evidence_hash',repeat('c',64),
  'terminal_key',intent->>'intent_id','disposition','bound','commitment_id',commit_id,'terminal_at',clock_timestamp()));
 if response->>'disposition'<>'bound' then raise exception 'Anime bound terminal missing';end if;

 term_evidence:=jsonb_build_object('commitment_id',commit_id,'hold_id',hold_id,'original_hash',repeat('c',64),
  'supplier_id',supplier,'original_minor',24000,'surviving_minor',12000,'release_minor',12000,'currency','PHP',
  'accepted',jsonb_build_array(jsonb_build_object('line_no',1,'amount_minor',12000,'delivery_id',gen_random_uuid(),'inspection_id',gen_random_uuid())),
  'remaining',jsonb_build_array(jsonb_build_object('line_no',2,'amount_minor',12000)),
  'delivery_history','[]'::jsonb,'reason','QA mutual termination evidence','proposer',gen_random_uuid());
 term_payload:=jsonb_build_object('termination_id',term_id,'evidence_hash',encode(sha256(convert_to(term_evidence::text,'UTF8')),'hex'),
  'accepted_by',gen_random_uuid(),'evidence',term_evidence);
 response:=loxada_link.dispatch('anime-v3-classroom','anime.termination.request',term_payload);
 if response->>'status'<>'accepted' then raise exception 'Anime termination request not accepted';end if;
 execute 'set local role authenticated';
 if public.hq_anime_exceptional_command('approve_termination',jsonb_build_object('id',term_id,'key',term_key,
  'evidence_hash',term_payload->>'evidence_hash','reason','QA exact-scope Executive termination approval',
  'expires_at',clock_timestamp()+interval '1 hour'))<>term_id then raise exception 'Anime termination decision failed';end if;
 execute 'reset role';
 select * into strict job_row from loxada_link.job where peer='anime-v3-classroom' and operation='anime.termination.decision' and effect_key=term_key::text;
 decision_payload:=job_row.payload;
 perform loxada_link.on_result(job_row,jsonb_build_object('status','accepted','termination_id',term_id,'decision_id',term_key,
  'evidence_hash',term_payload->>'evidence_hash','outcome','effective','decided_at',clock_timestamp()));
 if (select bound_minor from loxada_hq.budget_exposure where id=budget_id)<>12000
  or (select available_minor from loxada_hq.budget_exposure where id=budget_id)<>18000
  or (select released_minor from loxada_hq.budget_exposure where id=budget_id)<>12000 then
  raise exception 'Anime partial termination budget exposure was not conserved';end if;
 workspace:=public.hq_anime_exceptional_workspace();
 if jsonb_array_length(workspace->'refund_requests')<2 or jsonb_array_length(workspace->'termination_requests')<1 then
  raise exception 'HQ Anime exceptional workspace incomplete';end if;
end $$;
select 'HQ Anime refund, no-grant, and bounded termination circulation regression passed' result;
rollback;
