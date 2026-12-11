-- FR-HQ05/FR-BI15/NFR16: scoped factual connection and pipeline observations.
-- Connection observations do not establish critical-journey or overall service health.
create function public.hq_technical_health(p_hours integer default 24) returns jsonb
language plpgsql security definer set search_path=pg_catalog as $$
declare a loxada_hq.account; observed timestamptz:=clock_timestamp(); since_at timestamptz; result jsonb;
begin
 select * into a from loxada_hq.account where auth_id=loxada_enrollment.subject() and active;
 if a.id is null or a.role<>'technical_administrator' then raise exception 'not authorized' using errcode='42501';end if;
 if p_hours is null or p_hours not in(1,6,24,72,168) then raise exception 'invalid observation period';end if;
 since_at:=observed-make_interval(hours=>p_hours);
 select jsonb_build_object('observed_at',observed,'since',since_at,'peers',
 (select jsonb_agg(jsonb_build_object('peer',x.peer,'last_check_at',p.finished_at,'last_check_state',p.state,'last_check_result',p.last_status,'completed_checks',coalesce(t.completed,0),'accepted_checks',coalesce(t.accepted,0),'review_checks',coalesce(t.reviewed,0),'waiting_jobs',coalesce(q.waiting,0),'review_jobs',coalesce(q.reviewed,0),'oldest_waiting_at',q.oldest) order by x.peer)
 from (values ('manga-v3-classroom'),('anime-v3-classroom'),('merch-v3-classroom')) x(peer)
 left join lateral (select finished_at,state,last_status from loxada_link.job where peer=x.peer and operation='ping' and finished_at is not null order by finished_at desc,id desc limit 1) p on true
 left join lateral (select count(*) filter(where finished_at>=since_at) completed,count(*) filter(where finished_at>=since_at and state='done' and last_status='accepted') accepted,count(*) filter(where finished_at>=since_at and state='review') reviewed from loxada_link.job where peer=x.peer and operation='ping') t on true
 left join lateral (select count(*) filter(where state in ('pending','inflight')) waiting,count(*) filter(where state='review') reviewed,min(created_at) filter(where state in ('pending','inflight')) oldest from loxada_link.job where peer=x.peer) q on true),
 'sources',(select coalesce(jsonb_agg(jsonb_build_object('department',s.department,'enabled',s.enabled,'received',coalesce(i.received,0),'applied',coalesce(i.applied,0),'waiting',coalesce(i.waiting,0),'last_received_at',i.last_received,'last_applied_at',i.last_applied,'quarantined',coalesce(k.quarantined,0)) order by s.department),'[]'::jsonb)
 from loxada_dw.source_registry s
 left join lateral(select count(*) filter(where received_at>=since_at) received,count(*) filter(where applied_at>=since_at) applied,count(*) filter(where applied_at is null) waiting,max(received_at) last_received,max(applied_at) last_applied from loxada_dw.inbox where source_id=s.source_id)i on true
 left join lateral(select count(*) quarantined from loxada_link.event_quarantine where source_namespace=s.namespace)k on true),
 'worker',(select jsonb_build_object('runs',count(*) filter(where started_at>=since_at),'completed',count(*) filter(where finished_at>=since_at and outcome='done'),'errors',count(*) filter(where finished_at>=since_at and error_state is not null),'last_started_at',max(started_at),'last_completed_at',max(finished_at)) from loxada_link.worker_attempt),
 'journey_coverage','unobserved'
 ) into result;
 return result;
end $$;
revoke all on function public.hq_technical_health(integer) from public,anon,authenticated,service_role;
grant execute on function public.hq_technical_health(integer) to authenticated;