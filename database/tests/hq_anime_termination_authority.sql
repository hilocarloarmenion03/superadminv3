begin;
do $$
declare auth_user uuid;sid uuid:=gen_random_uuid();budget_id uuid:=gen_random_uuid();intent_id uuid:=gen_random_uuid();supplier uuid:=gen_random_uuid();
 hold_id uuid;commit_id uuid:=gen_random_uuid();term_id uuid:=gen_random_uuid();term_key uuid:=gen_random_uuid();
 line1 jsonb;line2 jsonb;intent jsonb;evidence jsonb;packet jsonb;response jsonb;j loxada_link.job;workspace jsonb;
begin
 select auth_id into strict auth_user from loxada_hq.account where active and role='executive';
 insert into auth.sessions(id,user_id,created_at) values(sid,auth_user,clock_timestamp());
 perform set_config('request.jwt.claims',jsonb_build_object('sub',auth_user,'session_id',sid,'role','authenticated')::text,true);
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
 response:=loxada_link.dispatch('anime-v3-classroom','anime.authority.terminal',jsonb_build_object('hold_id',hold_id,
  'intent_id',intent->>'intent_id','version',1,'evidence_hash',repeat('c',64),'terminal_key',intent->>'intent_id',
  'disposition','bound','commitment_id',commit_id,'terminal_at',clock_timestamp()));
 if response->>'disposition'<>'bound' then raise exception 'Bound terminal missing';end if;
 evidence:=jsonb_build_object('commitment_id',commit_id,'hold_id',hold_id,'original_hash',repeat('c',64),'supplier_id',supplier,
  'original_minor',24000,'surviving_minor',12000,'release_minor',12000,'currency','PHP',
  'accepted',jsonb_build_array(jsonb_build_object('line_no',1,'amount_minor',12000,'delivery_id',gen_random_uuid(),'inspection_id',gen_random_uuid())),
  'remaining',jsonb_build_array(jsonb_build_object('line_no',2,'amount_minor',12000)),
  'delivery_history','[]'::jsonb,'reason','QA mutual termination evidence','proposer',gen_random_uuid());
 packet:=jsonb_build_object('termination_id',term_id,'evidence_hash',encode(sha256(convert_to(evidence::text,'UTF8')),'hex'),
  'accepted_by',gen_random_uuid(),'evidence',evidence);
 response:=loxada_link.dispatch('anime-v3-classroom','anime.termination.request',packet);
 if response->>'status'<>'accepted' then raise exception 'Termination request not accepted';end if;
 execute 'set local role authenticated';
 if public.hq_anime_exceptional_command('approve_termination',jsonb_build_object('id',term_id,'key',term_key,
  'evidence_hash',packet->>'evidence_hash','reason','QA exact-scope Executive approval','expires_at',clock_timestamp()+interval '1 hour'))<>term_id then
  raise exception 'Termination decision not queued';end if;
 execute 'reset role';
 select * into strict j from loxada_link.job where peer='anime-v3-classroom' and operation='anime.termination.decision' and effect_key=term_key::text;
 perform loxada_link.on_result(j,jsonb_build_object('status','accepted','termination_id',term_id,'decision_id',term_key,
  'evidence_hash',packet->>'evidence_hash','outcome','effective','decided_at',clock_timestamp()));
 if (select bound_minor from loxada_hq.budget_exposure where id=budget_id)<>12000
  or (select available_minor from loxada_hq.budget_exposure where id=budget_id)<>18000
  or (select released_minor from loxada_hq.budget_exposure where id=budget_id)<>12000 then
  raise exception 'Termination exposure not conserved';end if;
 workspace:=public.hq_anime_exceptional_workspace();
 if jsonb_typeof(workspace->'termination_requests'->0->'request_payload'->'evidence'->'release_minor') is distinct from 'string'
  or jsonb_typeof(workspace->'termination_requests'->0->'released_minor') is distinct from 'string' then
  raise exception 'Termination amount lost exact minor-unit precision';end if;
end $$;
select 'HQ Anime termination decision and exposure-release regression passed' result;
rollback;
