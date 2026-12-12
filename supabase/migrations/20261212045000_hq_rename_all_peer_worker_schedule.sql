-- The same existing minute worker now sends to all three departments.
do $$
declare old_job bigint;new_job bigint;
begin
 select jobid into new_job from cron.job where jobname='loxada-hq-v3-all-peer-signed-transport' and active limit 1;
 select jobid into old_job from cron.job where jobname='loxada-hq-v3-merch-signed-transport' and active limit 1;
 if new_job is null then
  if old_job is not null then perform cron.unschedule(old_job);end if;
  perform cron.schedule('loxada-hq-v3-all-peer-signed-transport','* * * * *','call loxada_link.run_peer_worker()');
 elsif old_job is not null then
  perform cron.unschedule(old_job);
 end if;
end $$;
