-- Correct the PL/pgSQL variable/column name collision in Anime termination outcome reconciliation.
create or replace function loxada_hq.record_anime_termination_outcome(p jsonb,v jsonb) returns void
language plpgsql set search_path=pg_catalog as $$
declare r loxada_hq.anime_termination_request;h loxada_hq.anime_authority_hold;i loxada_hq.anime_acquisition_intent;
 bid uuid;v_outcome text;at_time timestamptz;ev jsonb;released bigint;surviving bigint;
begin
 select hold_id into strict bid from loxada_hq.anime_termination_request where id=(p->>'termination_id')::uuid;
 select budget_id into strict bid from loxada_hq.anime_authority_hold where id=(select hold_id from loxada_hq.anime_termination_request where id=(p->>'termination_id')::uuid);
 perform 1 from loxada_hq.budget where id=bid for update;
 select * into strict r from loxada_hq.anime_termination_request where id=(p->>'termination_id')::uuid for update;
 if p is distinct from r.decision_payload or v->>'status' is distinct from 'accepted'
  or (v->>'termination_id',v->>'decision_id',v->>'evidence_hash') is distinct from
     (r.id::text,r.decision_id::text,r.request_payload->>'evidence_hash') then
  raise exception 'Anime termination decision receipt mismatch';end if;
 v_outcome:=v->>'outcome';at_time:=(v->>'decided_at')::timestamptz;
 if at_time is null or at_time<r.decided_at or at_time>clock_timestamp()+interval '15 seconds'
  or not((r.decision='approve' and (v_outcome='stale' or (v_outcome='effective' and at_time<=r.expires_at)))
    or (r.decision='decline' and v_outcome='declined')) then
  raise exception 'Anime termination outcome invalid';end if;
 if r.outcome is not null then if (r.outcome,r.outcome_at) is distinct from (v_outcome,at_time) then raise exception 'Anime termination outcome conflict';end if;return;end if;
 if v_outcome='effective' then
  select * into strict h from loxada_hq.anime_authority_hold where id=r.hold_id for update;
  select * into strict i from loxada_hq.anime_acquisition_intent where id=h.intent_id;
  ev:=r.request_payload->'evidence';released:=(ev->>'release_minor')::bigint;surviving:=(ev->>'surviving_minor')::bigint;
  if h.state<>'bound' or h.terminal->>'commitment_id' is distinct from ev->>'commitment_id'
   or h.amount_minor::numeric<>released::numeric+surviving::numeric
   or (select count(*) from loxada_hq.anime_exposure_release where hold_id=h.id)>0 then
   raise exception 'Anime exposure release outside bound original authority';end if;
  insert into loxada_hq.anime_exposure_release(request_id,hold_id,original_minor,surviving_minor,released_minor,source_effective_at)
   values(r.id,h.id,h.amount_minor,surviving,released,at_time);
 end if;
 update loxada_hq.anime_termination_request set outcome=v_outcome,outcome_at=at_time where id=r.id;
end $$;

