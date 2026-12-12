-- Preserve exact minor-unit integers across the JSON workspace boundary.
create or replace function public.hq_anime_exceptional_workspace() returns jsonb
language plpgsql security definer set search_path=pg_catalog as $$
begin
 perform loxada_hq.executive_actor();
 return jsonb_build_object(
  'refund_delegations',coalesce((select jsonb_agg(to_jsonb(x) order by granted_at desc) from
   (select id,staff_key,evidence,valid_until,granted_by,granted_at,revoked_at
    from loxada_hq.anime_finance_review_delegation order by granted_at desc limit 100)x),'[]'),
  'refund_requests',coalesce((select jsonb_agg(to_jsonb(x) order by received_at desc) from
   (select id,request,amount_minor::text as amount_minor,evidence_hash,delegation_id,received_at,decision_id,decision,
     decision_evidence,decided_at,expires_at,authority_id,terminal,terminal_at
    from loxada_hq.anime_refund_request order by received_at desc limit 100)x),'[]'),
  'termination_requests',coalesce((select jsonb_agg(to_jsonb(x) order by received_at desc) from
   (select r.id,r.hold_id,
     r.request_payload || jsonb_build_object('evidence',
      (r.request_payload->'evidence') || jsonb_build_object(
       'original_minor',r.request_payload#>>'{evidence,original_minor}',
       'surviving_minor',r.request_payload#>>'{evidence,surviving_minor}',
       'release_minor',r.request_payload#>>'{evidence,release_minor}'
      )) as request_payload,
     r.request_hash,r.received_at,r.decision_id,r.decision,r.decision_evidence,r.decided_at,r.expires_at,r.outcome,r.outcome_at,
     x.original_minor::text as original_minor,x.surviving_minor::text as surviving_minor,
     x.released_minor::text as released_minor,x.reconciled_at
    from loxada_hq.anime_termination_request r left join loxada_hq.anime_exposure_release x on x.request_id=r.id
    order by r.received_at desc limit 100)x),'[]')
 );
end $$;
notify pgrst,'reload schema';
