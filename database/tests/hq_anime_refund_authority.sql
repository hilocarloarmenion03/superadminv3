begin;
do $$
declare actor uuid;auth_user uuid;sid uuid:=gen_random_uuid();reviewer uuid:=gen_random_uuid();
 delegation uuid:=gen_random_uuid();grant_id uuid:=gen_random_uuid();proposal uuid:=gen_random_uuid();
 proposal2 uuid:=gen_random_uuid();decline_id uuid:=gen_random_uuid();exp timestamptz;req jsonb;response jsonb;j loxada_link.job;workspace jsonb;
begin
 select id,auth_id into strict actor,auth_user from loxada_hq.account where active and role='executive';
 insert into auth.sessions(id,user_id,created_at) values(sid,auth_user,clock_timestamp());
 perform set_config('request.jwt.claims',jsonb_build_object('sub',auth_user,'session_id',sid,'role','authenticated')::text,true);
 exp:=clock_timestamp()+interval '2 hours';
 execute 'set local role authenticated';
 if public.hq_anime_exceptional_command('delegate_reviewer',jsonb_build_object('key',delegation,'staff',reviewer,
  'evidence','Qualified independent refund reviewer; rollback fixture','expires_at',exp))<>delegation then raise exception 'Reviewer delegation failed';end if;
 execute 'reset role';
 select * into strict j from loxada_link.job where peer='anime-v3-classroom' and operation='anime.refund.delegation' and effect_key=delegation::text;
 perform loxada_link.on_result(j,jsonb_build_object('status','accepted','delegation_id',delegation));
 req:=jsonb_build_object('proposal_id',proposal,'case_id',gen_random_uuid(),'bill_id',gen_random_uuid(),'charge_id',gen_random_uuid(),
  'amount_minor','11999','currency','PHP','evidence_hash',repeat('a',64),'proposer',gen_random_uuid(),'reviewer',reviewer,'delegation_id',delegation);
 response:=loxada_link.dispatch('anime-v3-classroom','anime.refund.request',req);
 if response->>'status'<>'accepted' then raise exception 'Refund request not accepted';end if;
 execute 'set local role authenticated';
 if public.hq_anime_exceptional_command('authorize_refund',jsonb_build_object('key',grant_id,'id',proposal,'evidence_hash',repeat('a',64),
  'amount_minor','11999','expires_at',clock_timestamp()+interval '1 hour','reason','Exact-scope rollback approval'))<>proposal then raise exception 'Refund authorization failed';end if;
 execute 'reset role';
 select * into strict j from loxada_link.job where peer='anime-v3-classroom' and operation='anime.refund.grant' and effect_key=grant_id::text;
 perform loxada_link.on_result(j,jsonb_build_object('status','accepted','authority_id',grant_id));
 response:=loxada_link.dispatch('anime-v3-classroom','anime.refund.terminal',jsonb_build_object('authority_id',grant_id,'proposal_id',proposal,
  'evidence_hash',repeat('a',64),'amount_minor','11999','currency','PHP','disposition','consumed','operation_id',gen_random_uuid()));
 if response->>'status'<>'accepted' or response->>'disposition'<>'consumed' then raise exception 'Refund terminal mismatch';end if;
 req:=jsonb_build_object('proposal_id',proposal2,'case_id',gen_random_uuid(),'bill_id',gen_random_uuid(),'charge_id',gen_random_uuid(),
  'amount_minor','2500','currency','PHP','evidence_hash',repeat('b',64),'proposer',gen_random_uuid(),'reviewer',reviewer,'delegation_id',delegation);
 perform loxada_link.dispatch('anime-v3-classroom','anime.refund.request',req);
 execute 'set local role authenticated';
 if public.hq_anime_exceptional_command('decline_refund',jsonb_build_object('key',decline_id,'id',proposal2,'evidence_hash',repeat('b',64),
  'amount_minor','2500','reason','Declined after independent review; rollback fixture'))<>proposal2 then raise exception 'Refund decline failed';end if;
 execute 'reset role';
 select * into strict j from loxada_link.job where peer='anime-v3-classroom' and operation='anime.refund.no_grant' and effect_key=decline_id::text;
 perform loxada_link.on_result(j,jsonb_build_object('status','accepted','proposal_id',proposal2,'decision_id',decline_id));
 workspace:=public.hq_anime_exceptional_workspace();
 if jsonb_array_length(workspace->'refund_requests')<2 then raise exception 'Refund workspace projection incomplete';end if;
 if jsonb_typeof(workspace->'refund_requests'->0->'amount_minor') is distinct from 'string' then raise exception 'Refund amount lost exact minor-unit precision';end if;
end $$;
select 'HQ Anime refund delegation, grant, terminal, and no-grant circulation passed' result;
rollback;
