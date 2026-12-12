begin;
do $$
declare body text; dispatch_body text; result_body text; exposure_view text; au uuid; sid uuid:=gen_random_uuid(); status_value jsonb;
begin
 if loxada_link.identity() is distinct from 'hq-v3-classroom' then raise exception 'Wrong system'; end if;
 if not exists(select 1 from loxada_link.peer_key where peer='anime-v3-classroom' and direction='send' and enabled
  and capabilities @> array['anime.authority.grant','anime.authority.no_grant','anime.refund.delegation','anime.refund.grant','anime.refund.no_grant','anime.termination.decision']::text[]) then
  raise exception 'Anime outbound authority capabilities missing';end if;
 if not exists(select 1 from loxada_link.peer_key where peer='anime-v3-classroom' and direction='receive' and enabled
  and capabilities @> array['anime.authority.intent','anime.authority.terminal','anime.authority.cancel','anime.refund.request','anime.refund.terminal','anime.termination.request']::text[]) then
  raise exception 'Anime inbound authority capabilities missing';end if;
 if not exists(select 1 from loxada_link.peer_key where peer='manga-v3-classroom' and direction='send' and enabled
  and capabilities @> array['manga.authority.grant','manga.authority.no_grant']::text[]) then raise exception 'Manga outbound authority capabilities missing';end if;
 if not exists(select 1 from loxada_link.peer_key where peer='manga-v3-classroom' and direction='receive' and enabled
  and capabilities @> array['manga.authority.intent','manga.authority.terminal']::text[]) then raise exception 'Manga inbound authority capabilities missing';end if;
 if (select count(*) from loxada_link.worker_peer_config where enabled and peer in ('anime-v3-classroom','manga-v3-classroom','merch-v3-classroom'))<>3 then
  raise exception 'All three peer workers must be configured';end if;
 select pg_get_functiondef('loxada_link.run_peer_worker()'::regprocedure) into body;
 if body not like '%uiwwpxxeperqjmcqcnme.supabase.co%' or body not like '%apbffzvkvwgsttykjeea.supabase.co%'
  or body not like '%qmweyqzscopogtfkuxql.supabase.co%' then raise exception 'Worker destination allowlist incomplete';end if;
 if not exists(select 1 from cron.job where active and command='call loxada_link.run_peer_worker()') then raise exception 'Scheduled worker missing';end if;
 select pg_get_functiondef('loxada_link.dispatch(text,text,jsonb)'::regprocedure) into dispatch_body;
 if dispatch_body not like '%anime.refund.request%' or dispatch_body not like '%anime.termination.request%'
  or dispatch_body not like '%manga.authority.intent%' or dispatch_body not like '%authority.intent%' then
  raise exception 'HQ dispatch does not retain all three department handlers';end if;
 select pg_get_functiondef('loxada_link.on_result(loxada_link.job,jsonb)'::regprocedure) into result_body;
 if result_body not like '%anime.refund.no_grant%' or result_body not like '%anime.termination.decision%'
  or result_body not like '%manga.authority.no_grant%' then raise exception 'HQ result reconciliation incomplete';end if;
 select pg_get_viewdef('loxada_hq.budget_exposure'::regclass,true) into exposure_view;
 if exposure_view not like '%anime_exposure_release%' or exposure_view not like '%manga_authority_hold%' then
  raise exception 'Shared budget exposure does not include all departments and Anime releases';end if;
 if not has_function_privilege('authenticated','public.hq_anime_exceptional_command(text,jsonb)','EXECUTE')
  or not has_function_privilege('authenticated','public.hq_anime_exceptional_workspace()','EXECUTE') then
  raise exception 'HQ exceptional workspace is not exposed to authenticated Executive flow';end if;
 select auth_id into strict au from loxada_hq.account where active and role='executive';
 insert into auth.sessions(id,user_id,created_at) values(sid,au,clock_timestamp());
 perform set_config('request.jwt.claims',jsonb_build_object('sub',au,'session_id',sid,'role','authenticated')::text,true);
 execute 'set local role authenticated';
 status_value:=public.integration_status();
 if not exists(select 1 from jsonb_array_elements(status_value->'peers') p where p->>'peer'='anime-v3-classroom'
  and p->>'worker_enabled'='true' and p->'send_capabilities' @> '["anime.refund.grant"]'::jsonb
  and p->'receive_capabilities' @> '["anime.refund.request"]'::jsonb) then raise exception 'Authenticated Anime status projection incomplete';end if;
 if not exists(select 1 from jsonb_array_elements(status_value->'peers') p where p->>'peer'='manga-v3-classroom'
  and p->>'worker_enabled'='true' and p->'send_capabilities' @> '["manga.authority.grant"]'::jsonb
  and p->'receive_capabilities' @> '["manga.authority.intent"]'::jsonb) then raise exception 'Authenticated Manga status projection incomplete';end if;
 execute 'reset role';
end $$;
select 'HQ all-peer worker and Anime/Manga authority configuration regression passed' as result;
rollback;
