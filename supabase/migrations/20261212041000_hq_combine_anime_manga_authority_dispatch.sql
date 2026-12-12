-- Preserve the concurrently completed Manga publisher authority while adding Anime exceptional operations.
create or replace view loxada_hq.budget_exposure as
with merch as (
 select b.id,b.limit_minor,
  coalesce(sum(h.amount_minor) filter(where h.state='reserved'),0::numeric) reserved_minor,
  coalesce(sum(h.amount_minor-coalesce(r.released_minor,0::bigint)) filter(where h.state='bound'),0::numeric) bound_minor,
  b.limit_minor::numeric-coalesce(sum(h.amount_minor-case when h.state='bound' then coalesce(r.released_minor,0::bigint) else 0::bigint end) filter(where h.state in('reserved','bound')),0::numeric) available_minor,
  coalesce(sum(h.amount_minor) filter(where h.state='bound'),0::numeric) original_bound_minor,
  coalesce(sum(r.released_minor) filter(where h.state='bound'),0::numeric) released_minor
 from loxada_hq.budget b left join loxada_hq.authority_hold h on h.budget_id=b.id
 left join loxada_hq.merch_exposure_release r on r.hold_id=h.id group by b.id,b.limit_minor
), anime as (
 select h.budget_id,
  coalesce(sum(h.amount_minor) filter(where h.state='reserved'),0::numeric) reserved,
  coalesce(sum(h.amount_minor-coalesce(r.released_minor,0)) filter(where h.state='bound'),0::numeric) bound,
  coalesce(sum(h.amount_minor) filter(where h.state='bound'),0::numeric) original_bound,
  coalesce(sum(r.released_minor) filter(where h.state='bound'),0::numeric) released
 from loxada_hq.anime_authority_hold h left join loxada_hq.anime_exposure_release r on r.hold_id=h.id group by h.budget_id
), manga as (
 select budget_id,coalesce(sum(amount_minor) filter(where state='reserved'),0::numeric) reserved,
  coalesce(sum(amount_minor) filter(where state='bound'),0::numeric) bound
 from loxada_hq.manga_authority_hold group by budget_id
)
select m.id,m.limit_minor,
 m.reserved_minor+coalesce(a.reserved,0)+coalesce(g.reserved,0) reserved_minor,
 m.bound_minor+coalesce(a.bound,0)+coalesce(g.bound,0) bound_minor,
 m.available_minor-coalesce(a.reserved,0)-coalesce(a.bound,0)-coalesce(g.reserved,0)-coalesce(g.bound,0) available_minor,
 m.original_bound_minor+coalesce(a.original_bound,0)+coalesce(g.bound,0) original_bound_minor,
 m.released_minor+coalesce(a.released,0) released_minor
from merch m left join anime a on a.budget_id=m.id left join manga g on g.budget_id=m.id;

create or replace function loxada_link.dispatch(p_peer text,p_operation text,p_payload jsonb) returns jsonb
language plpgsql set search_path=pg_catalog as $$
begin
 if p_operation='ping' and p_payload='{}'::jsonb then return jsonb_build_object('status','accepted','peer',loxada_link.identity());end if;
 if p_peer='merch-v3-classroom' then
  case p_operation
   when 'warehouse.event' then return loxada_link.receive_event(p_peer,p_payload);
   when 'authority.termination_request' then return loxada_link.receive_merch_termination(p_peer,p_payload);
   when 'authority.intent' then return loxada_link.receive_intent(p_peer,p_payload);
   when 'authority.terminal' then return loxada_link.receive_terminal(p_peer,p_payload);
   when 'analytics.query' then return loxada_link.receive_merch_analytics(p_peer,p_payload);
   when 'warehouse.manifest' then return loxada_link.receive_merch_manifest(p_peer,p_payload);
   when 'refund.routine_used' then return loxada_link.receive_routine_cancel_usage(p_peer,p_payload);
   when 'refund.request' then return loxada_link.receive_refund_request(p_peer,p_payload);
   when 'refund.terminal' then return loxada_link.receive_refund_terminal(p_peer,p_payload);
   when 'warehouse.period' then return loxada_link.receive_period_revision(p_peer,p_payload);
   else null;
  end case;
 elsif p_peer='anime-v3-classroom' then
  case p_operation
   when 'anime.authority.cancel' then return loxada_link.receive_anime_cancel(p_payload);
   when 'anime.authority.intent' then return loxada_link.receive_anime_intent(p_payload);
   when 'anime.authority.terminal' then return loxada_link.receive_anime_terminal(p_payload);
   when 'anime.refund.request' then return loxada_link.receive_anime_refund_request(p_peer,p_payload);
   when 'anime.refund.terminal' then return loxada_link.receive_anime_refund_terminal(p_peer,p_payload);
   when 'anime.termination.request' then return loxada_link.receive_anime_termination_request(p_peer,p_payload);
   else null;
  end case;
 elsif p_peer='manga-v3-classroom' then
  case p_operation
   when 'manga.authority.intent' then return loxada_link.receive_manga_intent(p_payload);
   when 'manga.authority.terminal' then return loxada_link.receive_manga_terminal(p_payload);
   else null;
  end case;
 end if;
 raise exception 'operation unavailable' using errcode='22023';
end $$;

create or replace function loxada_link.on_result(p_job loxada_link.job,p_result jsonb) returns void
language plpgsql set search_path=pg_catalog as $$
begin
 if p_job.operation='authority.termination_decision' and p_result->>'status'='accepted' then perform loxada_hq.record_merch_termination_outcome(p_job.payload,p_result);end if;
 if p_job.operation='ping' and p_result->>'status'='accepted' and p_result->>'peer' is distinct from p_job.peer then raise exception 'peer response mismatch';end if;
 if p_job.peer='anime-v3-classroom' and p_job.operation='anime.authority.no_grant' and p_result->>'status'='accepted'
  and (p_result->>'decision_id',p_result->>'intent_id') is distinct from (p_job.payload->>'decision_id',p_job.payload->>'intent_id') then raise exception 'Anime no-grant receipt mismatch';end if;
 if p_job.peer='anime-v3-classroom' and p_job.operation='anime.authority.grant' and p_result->>'status'='accepted'
  and p_result->>'hold_id' is distinct from p_job.payload->>'hold_id' then raise exception 'Anime grant receipt mismatch';end if;
 if p_job.peer='manga-v3-classroom' and p_job.operation='manga.authority.grant' and p_result->>'status'='accepted'
  and p_result->>'hold_id' is distinct from p_job.payload->>'hold_id' then raise exception 'Manga grant receipt mismatch';end if;
 if p_job.peer='manga-v3-classroom' and p_job.operation='manga.authority.no_grant' and p_result->>'status'='accepted'
  and (p_result->>'intent_id',p_result->>'decision') is distinct from (p_job.payload->>'intent_id',p_job.payload->>'decision') then raise exception 'Manga no-grant receipt mismatch';end if;
 if p_job.operation='authority.grant' and p_result->>'status'='accepted' and p_result->>'hold_id' is distinct from p_job.payload->>'hold_id' then raise exception 'grant response mismatch';end if;
 if p_job.operation='customer.terms' and p_result->>'status'='accepted' then
  if (p_result->>'terms_id',p_result->>'revision',p_result->>'terms_hash') is distinct from (p_job.payload->>'terms_id',p_job.payload->>'revision',p_job.payload->>'terms_hash') then raise exception 'terms acknowledgement mismatch';end if;
  update loxada_hq.customer_terms set acknowledged_at=coalesce(acknowledged_at,clock_timestamp()) where id=(p_job.payload->>'terms_id')::uuid and terms_hash=p_result->>'terms_hash';if not found then raise exception 'terms publication missing';end if;
 end if;
 if p_job.operation='refund.routine_policy' and p_result->>'status'='accepted' then
  if (p_result->>'policy_id',p_result->>'approval_hash') is distinct from (p_job.payload->>'policy_id',p_job.payload->>'approval_hash') then raise exception 'routine policy acknowledgement mismatch';end if;
  update loxada_hq.routine_cancel_policy set acknowledged_at=coalesce(acknowledged_at,clock_timestamp()) where id=(p_job.payload->>'policy_id')::uuid and approval_hash=p_result->>'approval_hash';if not found then raise exception 'routine policy missing';end if;
 end if;
 if p_job.operation='refund.revoke_routine_policy' and p_result->>'status'='accepted' then
  if (p_result->>'policy_id',(p_result->>'revoked_at')::timestamptz,p_result->>'reason_hash') is distinct from (p_job.payload->>'policy_id',(p_job.payload->>'revoked_at')::timestamptz,p_job.payload->>'reason_hash') then raise exception 'routine revocation acknowledgement mismatch';end if;
  update loxada_hq.routine_cancel_policy set revocation_ack_at=coalesce(revocation_ack_at,clock_timestamp()) where id=(p_job.payload->>'policy_id')::uuid and revoked_at=(p_result->>'revoked_at')::timestamptz;if not found then raise exception 'routine policy missing';end if;
 end if;
 if p_job.operation='refund.grant' and p_result->>'status'='accepted' and p_result->>'authority_id' is distinct from p_job.payload->>'authority_id' then raise exception 'refund grant response mismatch';end if;
 if p_job.operation='refund.delegation' and p_result->>'status'='accepted' and p_result->>'delegation_id' is distinct from p_job.payload->>'delegation_id' then raise exception 'delegation response mismatch';end if;
 if p_job.operation='refund.revoke_delegation' and p_result->>'status'='accepted' then
  if (p_result->>'delegation_id',(p_result->>'revoked_at')::timestamptz,p_result->>'reason_hash') is distinct from (p_job.payload->>'delegation_id',(p_job.payload->>'revoked_at')::timestamptz,p_job.payload->>'reason_hash') then raise exception 'revocation receipt mismatch';end if;
  update loxada_hq.finance_review_delegation set revocation_ack_at=coalesce(revocation_ack_at,clock_timestamp()) where id=(p_job.payload->>'delegation_id')::uuid and revoked_at=(p_result->>'revoked_at')::timestamptz;if not found then raise exception 'revocation receipt missing source';end if;
 end if;
 if p_job.peer='anime-v3-classroom' and p_job.operation='anime.refund.delegation' and p_result->>'status'='accepted'
  and p_result->>'delegation_id' is distinct from p_job.payload->>'delegation_id' then raise exception 'Anime delegation receipt mismatch';end if;
 if p_job.peer='anime-v3-classroom' and p_job.operation='anime.refund.grant' and p_result->>'status'='accepted'
  and p_result->>'authority_id' is distinct from p_job.payload->>'authority_id' then raise exception 'Anime refund grant receipt mismatch';end if;
 if p_job.peer='anime-v3-classroom' and p_job.operation='anime.refund.no_grant' and p_result->>'status'='accepted'
  and (p_result->>'proposal_id',p_result->>'decision_id') is distinct from (p_job.payload->>'proposal_id',p_job.payload->>'decision_id') then raise exception 'Anime refund decline receipt mismatch';end if;
 if p_job.peer='anime-v3-classroom' and p_job.operation='anime.termination.decision' and p_result->>'status'='accepted' then
  perform loxada_hq.record_anime_termination_outcome(p_job.payload,p_result);
 end if;
end $$;

notify pgrst,'reload schema';
