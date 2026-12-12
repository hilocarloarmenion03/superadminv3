begin;
do $$
declare k text; body text;
begin
 if loxada_link.identity() is distinct from 'hq-v3-classroom' then raise exception 'Wrong system'; end if;
 if not exists(select 1 from loxada_link.peer_key where peer='anime-v3-classroom' and direction='send' and enabled and capabilities @> array['anime.authority.grant','anime.authority.no_grant']::text[]) then
  raise exception 'Anime outbound authority capabilities missing';
 end if;
 if not exists(select 1 from loxada_link.peer_key where peer='anime-v3-classroom' and direction='receive' and enabled and capabilities @> array['anime.authority.intent','anime.authority.terminal','anime.authority.cancel']::text[]) then
  raise exception 'Anime inbound authority capabilities missing';
 end if;
 select publishable_key into strict k from loxada_link.worker_peer_config where peer='merch-v3-classroom';
 insert into loxada_link.worker_peer_config(peer,publishable_key,enabled)
 values('anime-v3-classroom',k,true),('manga-v3-classroom',k,true);
 if (select count(*) from loxada_link.worker_peer_config where enabled and peer in ('anime-v3-classroom','manga-v3-classroom','merch-v3-classroom'))<>3 then
  raise exception 'All-peer worker configuration constraint failed';
 end if;
 select pg_get_functiondef('loxada_link.run_peer_worker()'::regprocedure) into body;
 if body not like '%uiwwpxxeperqjmcqcnme.supabase.co%'
    or body not like '%apbffzvkvwgsttykjeea.supabase.co%'
    or body not like '%qmweyqzscopogtfkuxql.supabase.co%' then
  raise exception 'Worker destination allowlist incomplete';
 end if;
 if not exists(select 1 from cron.job where active and command='call loxada_link.run_peer_worker()') then
  raise exception 'Scheduled worker missing';
 end if;
end $$;
select 'HQ all-peer worker and Anime authority configuration regression passed' as result;
rollback;
