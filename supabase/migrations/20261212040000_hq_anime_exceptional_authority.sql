-- Anime exceptional customer remedies and mutually agreed contract termination.
-- All commands are HQ Executive-only; all source messages remain signed and idempotent.

create table loxada_hq.anime_finance_review_delegation(
 id uuid primary key,staff_key uuid not null,evidence text not null check(length(trim(evidence)) between 1 and 1000),
 valid_until timestamptz not null,granted_by uuid not null references loxada_hq.account(id),
 granted_at timestamptz not null default clock_timestamp(),revoked_at timestamptz,
 check(valid_until>granted_at)
);
create table loxada_hq.anime_refund_request(
 id uuid primary key,request jsonb not null,amount_minor bigint not null check(amount_minor>0),
 evidence_hash text not null check(evidence_hash~'^[a-f0-9]{64}$'),
 delegation_id uuid not null references loxada_hq.anime_finance_review_delegation(id),
 received_at timestamptz not null default clock_timestamp(),
 decision_id uuid unique,decision text check(decision in('approved','declined')),decision_evidence text,
 decided_by uuid references loxada_hq.account(id),decided_at timestamptz,expires_at timestamptz,
 authority_id uuid unique,terminal jsonb,terminal_at timestamptz,
 check((decision is null and decision_id is null and decision_evidence is null and decided_by is null and decided_at is null and expires_at is null and authority_id is null)
    or (decision is not null and decision_id is not null and decision_evidence is not null and decided_by is not null and decided_at is not null)),
 check((decision='approved' and authority_id=decision_id and expires_at>decided_at)
    or (decision='declined' and authority_id is null and expires_at is null) or decision is null),
 check((terminal is null)=(terminal_at is null)),check(terminal is null or decision='approved')
);
create table loxada_hq.anime_termination_request(
 id uuid primary key,hold_id uuid not null references loxada_hq.anime_authority_hold(id),
 request_payload jsonb not null,request_hash text not null check(request_hash~'^[a-f0-9]{64}$'),
 received_at timestamptz not null default clock_timestamp(),
 decision_id uuid unique,decision text check(decision in('approve','decline')),decision_evidence text,
 decided_by uuid references loxada_hq.account(id),decided_at timestamptz,expires_at timestamptz,
 decision_payload jsonb,outcome text check(outcome in('effective','stale','declined')),outcome_at timestamptz,
 check((decision is null and decision_id is null and decision_evidence is null and decided_by is null and decided_at is null and expires_at is null and decision_payload is null)
    or (decision is not null and decision_id is not null and decision_evidence is not null and decided_by is not null and decided_at is not null and expires_at>decided_at and decision_payload is not null)),
 check((outcome is null)=(outcome_at is null)),
 check(outcome is null or (decision='approve' and outcome in('effective','stale')) or (decision='decline' and outcome='declined'))
);
create unique index anime_one_termination_hold on loxada_hq.anime_termination_request(hold_id) where outcome is null or outcome='effective';
create table loxada_hq.anime_exposure_release(
 request_id uuid primary key references loxada_hq.anime_termination_request(id),
 hold_id uuid not null unique references loxada_hq.anime_authority_hold(id),
 original_minor bigint not null check(original_minor>0),surviving_minor bigint not null check(surviving_minor>=0),
 released_minor bigint not null check(released_minor>0),source_effective_at timestamptz not null,
 reconciled_at timestamptz not null default clock_timestamp(),
 check(original_minor::numeric=surviving_minor::numeric+released_minor)
);
alter table loxada_hq.anime_finance_review_delegation enable row level security;
alter table loxada_hq.anime_refund_request enable row level security;
alter table loxada_hq.anime_termination_request enable row level security;
alter table loxada_hq.anime_exposure_release enable row level security;
revoke all on loxada_hq.anime_finance_review_delegation,loxada_hq.anime_refund_request,loxada_hq.anime_termination_request,loxada_hq.anime_exposure_release from public,anon,authenticated,service_role;

create or replace view loxada_hq.budget_exposure as
with merch as (
 select b.id,b.limit_minor,
  coalesce(sum(h.amount_minor) filter(where h.state='reserved'),0::numeric) reserved_minor,
  coalesce(sum(h.amount_minor-coalesce(r.released_minor,0)) filter(where h.state='bound'),0::numeric) bound_minor,
  b.limit_minor::numeric-coalesce(sum(h.amount_minor-case when h.state='bound' then coalesce(r.released_minor,0) else 0 end) filter(where h.state in('reserved','bound')),0::numeric) available_minor,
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
)
select m.id,m.limit_minor,m.reserved_minor+coalesce(a.reserved,0) reserved_minor,
 m.bound_minor+coalesce(a.bound,0) bound_minor,
 m.available_minor-coalesce(a.reserved,0)-coalesce(a.bound,0) available_minor,
 m.original_bound_minor+coalesce(a.original_bound,0) original_bound_minor,
 m.released_minor+coalesce(a.released,0) released_minor
from merch m left join anime a on a.budget_id=m.id;

create function loxada_link.receive_anime_refund_request(p_peer text,p jsonb) returns jsonb
language plpgsql set search_path=pg_catalog as $$
declare k uuid;d loxada_hq.anime_finance_review_delegation;r loxada_hq.anime_refund_request;amt bigint;
begin
 if p_peer<>'anime-v3-classroom' or jsonb_typeof(p) is distinct from 'object'
  or (select count(*) from jsonb_object_keys(p))<>10
  or not(p ?& array['proposal_id','case_id','bill_id','charge_id','amount_minor','currency','evidence_hash','proposer','reviewer','delegation_id'])
  or p->>'currency' is distinct from 'PHP' or coalesce(p->>'amount_minor','')!~'^[1-9][0-9]{0,17}$'
  or coalesce(p->>'evidence_hash','')!~'^[a-f0-9]{64}$'
  or (p->>'proposer')::uuid is not distinct from (p->>'reviewer')::uuid then raise exception 'invalid Anime refund request';end if;
 k:=(p->>'proposal_id')::uuid;amt:=(p->>'amount_minor')::bigint;
 if k is null or (p->>'case_id')::uuid is null or (p->>'bill_id')::uuid is null or (p->>'charge_id')::uuid is null
  or (p->>'proposer')::uuid is null or (p->>'reviewer')::uuid is null then raise exception 'missing Anime refund reference';end if;
 select * into strict d from loxada_hq.anime_finance_review_delegation
  where id=(p->>'delegation_id')::uuid and staff_key=(p->>'reviewer')::uuid and revoked_at is null and valid_until>clock_timestamp() for share;
 select * into r from loxada_hq.anime_refund_request where id=k for update;
 if found then if r.request is distinct from p then raise exception 'Anime refund request conflict';end if;
  return jsonb_build_object('status','accepted','proposal_id',k);end if;
 insert into loxada_hq.anime_refund_request(id,request,amount_minor,evidence_hash,delegation_id)
 values(k,p,amt,p->>'evidence_hash',d.id);
 return jsonb_build_object('status','accepted','proposal_id',k);
end $$;

create function loxada_link.receive_anime_refund_terminal(p_peer text,p jsonb) returns jsonb
language plpgsql set search_path=pg_catalog as $$
declare r loxada_hq.anime_refund_request;
begin
 if p_peer<>'anime-v3-classroom' or jsonb_typeof(p) is distinct from 'object'
  or (select count(*) from jsonb_object_keys(p))<>7
  or not(p ?& array['authority_id','proposal_id','evidence_hash','amount_minor','currency','disposition','operation_id'])
  or p->>'currency' is distinct from 'PHP' or p->>'disposition' not in('consumed','never_consumed')
  or coalesce(p->>'amount_minor','')!~'^[1-9][0-9]{0,17}$'
  or (p->>'disposition'='consumed' and (p->>'operation_id')::uuid is null)
  or (p->>'disposition'='never_consumed' and p->'operation_id' is distinct from 'null'::jsonb) then
  raise exception 'invalid Anime refund terminal';end if;
 select * into strict r from loxada_hq.anime_refund_request where authority_id=(p->>'authority_id')::uuid for update;
 if (r.id,r.evidence_hash,r.amount_minor::text,'PHP'::text) is distinct from
    ((p->>'proposal_id')::uuid,p->>'evidence_hash',p->>'amount_minor',p->>'currency') then
  raise exception 'Anime refund terminal scope mismatch';end if;
 if r.terminal is not null and r.terminal is distinct from p then raise exception 'Anime refund terminal conflict';end if;
 update loxada_hq.anime_refund_request set terminal=p,terminal_at=coalesce(terminal_at,clock_timestamp()) where id=r.id;
 return jsonb_build_object('status','accepted','authority_id',r.authority_id,'disposition',p->>'disposition');
end $$;

create function loxada_link.receive_anime_termination_request(p_peer text,p jsonb) returns jsonb
language plpgsql set search_path=pg_catalog as $$
declare k uuid;h loxada_hq.anime_authority_hold%rowtype;i loxada_hq.anime_acquisition_intent%rowtype;
 r loxada_hq.anime_termination_request;v jsonb;line record;n integer;line_count integer;
 accepted_sum numeric;remaining_sum numeric;original_sum numeric;request_hash text;
begin
 if p_peer<>'anime-v3-classroom' or jsonb_typeof(p) is distinct from 'object'
  or (select count(*) from jsonb_object_keys(p))<>4
  or not(p ?& array['termination_id','evidence_hash','accepted_by','evidence']) then
  raise exception 'invalid Anime termination request';end if;
 k:=(p->>'termination_id')::uuid;v:=p->'evidence';
 if k is null or (p->>'accepted_by')::uuid is null or jsonb_typeof(v) is distinct from 'object'
  or (select count(*) from jsonb_object_keys(v))<>13
  or not(v ?& array['commitment_id','hold_id','original_hash','supplier_id','original_minor','surviving_minor','release_minor','currency','accepted','remaining','delivery_history','reason','proposer'])
  or p->>'evidence_hash' is distinct from encode(sha256(convert_to(v::text,'UTF8')),'hex')
  or coalesce(length(btrim(v->>'reason')),0) not between 1 and 4000
  or v->>'proposer' is null or (v->>'proposer')::uuid is not distinct from (p->>'accepted_by')::uuid
  or v->>'currency' is distinct from 'PHP'
  or jsonb_typeof(v->'accepted') is distinct from 'array'
  or jsonb_typeof(v->'remaining') is distinct from 'array'
  or jsonb_typeof(v->'delivery_history') is distinct from 'array'
  or coalesce(v->>'original_minor','')!~'^[1-9][0-9]{0,17}$'
  or coalesce(v->>'surviving_minor','')!~'^[0-9]{1,18}$'
  or coalesce(v->>'release_minor','')!~'^[1-9][0-9]{0,17}$' then
  raise exception 'invalid Anime termination evidence';end if;
 select * into strict h from loxada_hq.anime_authority_hold where id=(v->>'hold_id')::uuid for update;
 select * into strict i from loxada_hq.anime_acquisition_intent where id=h.intent_id;
 if h.state<>'bound' or h.terminal->>'disposition'<>'bound'
  or h.terminal->>'commitment_id' is distinct from v->>'commitment_id'
  or i.evidence_hash is distinct from v->>'original_hash'
  or i.supplier_id::text is distinct from v->>'supplier_id'
  or h.amount_minor::text is distinct from v->>'original_minor'
  or i.currency is distinct from v->>'currency'
  or i.payload->>'method' is distinct from 'per_accepted_episode'
  or i.payload#>>'{payment_schedule,trigger}' is distinct from 'each_accepted'
  or exists(select 1 from jsonb_array_elements(i.payload#>'{payment_schedule,advance_by_line}') x where (x#>>'{}')::numeric<>0) then
  raise exception 'Anime termination outside eligible original commitment';end if;
 line_count:=jsonb_array_length(i.payload->'lines');
 if jsonb_array_length(v->'accepted')+jsonb_array_length(v->'remaining')<>line_count then
  raise exception 'Anime termination lines are not a complete partition';end if;
 if exists(select 1 from jsonb_array_elements(v->'accepted') x
    where jsonb_typeof(x) is distinct from 'object' or (select count(*) from jsonb_object_keys(x))<>4
     or not(x ?& array['line_no','amount_minor','delivery_id','inspection_id'])
     or coalesce(x->>'line_no','')!~'^[1-9][0-9]*$'
     or coalesce(x->>'amount_minor','')!~'^[1-9][0-9]*$'
     or (x->>'delivery_id')::uuid is null or (x->>'inspection_id')::uuid is null)
  or exists(select 1 from jsonb_array_elements(v->'remaining') x
    where jsonb_typeof(x) is distinct from 'object' or (select count(*) from jsonb_object_keys(x))<>2
     or not(x ?& array['line_no','amount_minor'])
     or coalesce(x->>'line_no','')!~'^[1-9][0-9]*$'
     or coalesce(x->>'amount_minor','')!~'^[1-9][0-9]*$') then
  raise exception 'Anime termination line evidence invalid';end if;
 if (select count(distinct line_no) from (
   select (x->>'line_no')::integer line_no from jsonb_array_elements(v->'accepted') x
   union all select (x->>'line_no')::integer from jsonb_array_elements(v->'remaining') x
 ) q)<>line_count then raise exception 'Anime termination duplicate line';end if;
 for line in select value,ordinality from jsonb_array_elements(i.payload->'lines') with ordinality loop
  select count(*) into n from (
   select 1 from jsonb_array_elements(v->'accepted') x where (x->>'line_no')::integer=line.ordinality
    and (x->>'amount_minor')::bigint=(line.value->>'amount_minor')::bigint
   union all
   select 1 from jsonb_array_elements(v->'remaining') x where (x->>'line_no')::integer=line.ordinality
    and (x->>'amount_minor')::bigint=(line.value->>'amount_minor')::bigint
  ) q;
  if n<>1 then raise exception 'Anime termination line differs from original scope';end if;
 end loop;
 select coalesce(sum((x->>'amount_minor')::numeric),0) into accepted_sum from jsonb_array_elements(v->'accepted') x;
 select coalesce(sum((x->>'amount_minor')::numeric),0) into remaining_sum from jsonb_array_elements(v->'remaining') x;
 original_sum:=h.amount_minor;
 if accepted_sum<>(v->>'surviving_minor')::numeric or remaining_sum<>(v->>'release_minor')::numeric
  or accepted_sum+remaining_sum<>original_sum then raise exception 'Anime termination amount conservation failed';end if;
 request_hash:=encode(sha256(convert_to(p::text,'UTF8')),'hex');
 select * into r from loxada_hq.anime_termination_request where id=k for update;
 if found then if r.request_payload is distinct from p then raise exception 'Anime termination request conflict';end if;
  return jsonb_build_object('status','accepted','termination_id',k,'request_hash',r.request_hash);end if;
 if exists(select 1 from loxada_hq.anime_termination_request where hold_id=h.id and (outcome is null or outcome='effective')) then
  raise exception 'Anime termination already outstanding or effective';end if;
 insert into loxada_hq.anime_termination_request(id,hold_id,request_payload,request_hash)
 values(k,h.id,p,request_hash);
 return jsonb_build_object('status','accepted','termination_id',k,'request_hash',request_hash);
end $$;

create function loxada_hq.decide_anime_termination(actor uuid,op text,p jsonb) returns uuid
language plpgsql set search_path=pg_catalog as $$
declare r loxada_hq.anime_termination_request;v_decision text;ev text;expiry timestamptz;k uuid;payload jsonb;
begin
 if op not in('approve_termination','decline_termination') then raise exception 'invalid Anime termination action';end if;
 perform 1 from loxada_hq.account where id=actor and role='executive' and active for update;
 if not found then raise exception 'executive authority required' using errcode='42501';end if;
 select * into strict r from loxada_hq.anime_termination_request where id=(p->>'id')::uuid for update;
 k:=(p->>'key')::uuid;v_decision:=case when op='approve_termination' then 'approve' else 'decline' end;
 ev:=btrim(p->>'reason');expiry:=(p->>'expires_at')::timestamptz;
 if k is null or p->>'evidence_hash' is distinct from r.request_payload->>'evidence_hash'
  or coalesce(length(ev),0) not between 1 and 4000 or expiry is null then
  raise exception 'exact Anime termination evidence and reason required';end if;
 payload:=jsonb_build_object('termination_id',r.id,'decision_id',k,'evidence_hash',r.request_payload->>'evidence_hash',
  'decision',v_decision,'expires_at',expiry,'reason',ev);
 if r.decision is not null then
  if r.decision_payload is distinct from payload or r.decided_by is distinct from actor then raise exception 'Anime termination decision conflict';end if;
  return r.id;
 end if;
 if expiry<=clock_timestamp() then raise exception 'Anime termination decision already expired';end if;
 update loxada_hq.anime_termination_request set decision_id=k,decision=v_decision,decision_evidence=ev,
  decided_by=actor,decided_at=clock_timestamp(),expires_at=expiry,decision_payload=payload where id=r.id;
 perform loxada_link.enqueue('anime-v3-classroom','anime.termination.decision',k::text,payload);
 return r.id;
end $$;

create function loxada_hq.record_anime_termination_outcome(p jsonb,v jsonb) returns void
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
  or not((r.decision='approve' and (outcome='stale' or (v_outcome='effective' and at_time<=r.expires_at)))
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

create function public.hq_anime_exceptional_command(p_action text,p_data jsonb) returns uuid
language plpgsql security definer set search_path=pg_catalog as $$
declare actor uuid;k uuid;staff uuid;ev text;expiry timestamptz;d loxada_hq.anime_finance_review_delegation;
 r loxada_hq.anime_refund_request;result uuid;
begin
 actor:=loxada_hq.executive_actor();
 if jsonb_typeof(p_data) is distinct from 'object' or length(p_data::text)>12000 then raise exception 'invalid input';end if;
 k:=(p_data->>'key')::uuid;
 if p_action='delegate_reviewer' then
  staff:=(p_data->>'staff')::uuid;ev:=btrim(p_data->>'evidence');expiry:=(p_data->>'expires_at')::timestamptz;
  select * into d from loxada_hq.anime_finance_review_delegation where id=k;
  if found then if (d.staff_key,d.evidence,d.valid_until,d.granted_by) is distinct from (staff,ev,expiry,actor) then raise exception 'Anime reviewer delegation conflict';end if;return k;end if;
  if k is null or staff is null or expiry is null or expiry<=clock_timestamp() or coalesce(length(ev),0) not between 1 and 1000 then raise exception 'qualified Anime reviewer and validity required';end if;
  insert into loxada_hq.anime_finance_review_delegation(id,staff_key,evidence,valid_until,granted_by) values(k,staff,ev,expiry,actor);
  perform loxada_link.enqueue('anime-v3-classroom','anime.refund.delegation',k::text,
   jsonb_build_object('delegation_id',k,'staff_key',staff,'valid_until',expiry,'evidence_hash',encode(sha256(convert_to(ev,'UTF8')),'hex')));
  return k;
 elsif p_action in('authorize_refund','decline_refund') then
  select * into strict r from loxada_hq.anime_refund_request where id=(p_data->>'id')::uuid for update;
  if r.evidence_hash is distinct from p_data->>'evidence_hash' or r.amount_minor::text is distinct from p_data->>'amount_minor' then raise exception 'Anime refund request changed';end if;
  ev:=btrim(p_data->>'reason');
  if coalesce(length(ev),0) not between 1 and 4000 then raise exception 'Executive refund reason required';end if;
  if r.decision is not null then
   if r.decision_id is distinct from k or r.decision_evidence is distinct from ev or r.decided_by is distinct from actor then raise exception 'Anime refund decision conflict';end if;
   return r.id;
  end if;
  if p_action='authorize_refund' then
   expiry:=(p_data->>'expires_at')::timestamptz;
   select * into strict d from loxada_hq.anime_finance_review_delegation where id=r.delegation_id and revoked_at is null and valid_until>clock_timestamp() for share;
   if k is null or expiry is null or expiry<=clock_timestamp() or expiry>d.valid_until then raise exception 'Anime refund grant expiry invalid';end if;
   update loxada_hq.anime_refund_request set decision_id=k,decision='approved',decision_evidence=ev,decided_by=actor,decided_at=clock_timestamp(),expires_at=expiry,authority_id=k where id=r.id;
   perform loxada_link.enqueue('anime-v3-classroom','anime.refund.grant',k::text,
    jsonb_build_object('authority_id',k,'proposal_id',r.id,'evidence_hash',r.evidence_hash,'amount_minor',r.amount_minor::text,'currency','PHP','expires_at',expiry));
  else
   if k is null then raise exception 'decision key required';end if;
   update loxada_hq.anime_refund_request set decision_id=k,decision='declined',decision_evidence=ev,decided_by=actor,decided_at=clock_timestamp() where id=r.id;
   perform loxada_link.enqueue('anime-v3-classroom','anime.refund.no_grant',k::text,
    jsonb_build_object('proposal_id',r.id,'evidence_hash',r.evidence_hash,'decision_id',k,'reason',ev));
  end if;
  return r.id;
 elsif p_action in('approve_termination','decline_termination') then
  return loxada_hq.decide_anime_termination(actor,p_action,p_data);
 else raise exception 'invalid Anime exceptional action';end if;
end $$;

create function public.hq_anime_exceptional_workspace() returns jsonb
language plpgsql security definer set search_path=pg_catalog as $$
begin
 perform loxada_hq.executive_actor();
 return jsonb_build_object(
  'refund_delegations',coalesce((select jsonb_agg(to_jsonb(x) order by granted_at desc) from
   (select id,staff_key,evidence,valid_until,granted_by,granted_at,revoked_at from loxada_hq.anime_finance_review_delegation order by granted_at desc limit 100)x),'[]'),
  'refund_requests',coalesce((select jsonb_agg(to_jsonb(x) order by received_at desc) from
   (select id,request,amount_minor,evidence_hash,delegation_id,received_at,decision_id,decision,decision_evidence,decided_at,expires_at,authority_id,terminal,terminal_at from loxada_hq.anime_refund_request order by received_at desc limit 100)x),'[]'),
  'termination_requests',coalesce((select jsonb_agg(to_jsonb(x) order by received_at desc) from
   (select r.id,r.hold_id,r.request_payload,r.request_hash,r.received_at,r.decision_id,r.decision,r.decision_evidence,r.decided_at,r.expires_at,r.outcome,r.outcome_at,x.original_minor,x.surviving_minor,x.released_minor,x.reconciled_at
    from loxada_hq.anime_termination_request r left join loxada_hq.anime_exposure_release x on x.request_id=r.id order by r.received_at desc limit 100)x),'[]')
 );
end $$;

CREATE OR REPLACE FUNCTION loxada_link.dispatch(p_peer text,p_operation text,p_payload jsonb)
 RETURNS jsonb LANGUAGE plpgsql SET search_path=pg_catalog AS $function$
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
 end if;
 raise exception 'operation unavailable' using errcode='22023';
end$function$;

CREATE OR REPLACE FUNCTION loxada_link.on_result(p_job loxada_link.job,p_result jsonb)
 RETURNS void LANGUAGE plpgsql SET search_path=pg_catalog AS $function$
begin
 if p_job.operation='authority.termination_decision' and p_result->>'status'='accepted' then
  perform loxada_hq.record_merch_termination_outcome(p_job.payload,p_result);
 end if;
 if p_job.operation='ping' and p_result->>'status'='accepted' and p_result->>'peer' is distinct from p_job.peer then raise exception 'peer response mismatch';end if;
 if p_job.peer='anime-v3-classroom' and p_job.operation='anime.authority.no_grant' and p_result->>'status'='accepted'
  and (p_result->>'decision_id',p_result->>'intent_id') is distinct from (p_job.payload->>'decision_id',p_job.payload->>'intent_id') then raise exception 'Anime no-grant receipt mismatch';end if;
 if p_job.peer='anime-v3-classroom' and p_job.operation='anime.authority.grant' and p_result->>'status'='accepted'
  and p_result->>'hold_id' is distinct from p_job.payload->>'hold_id' then raise exception 'Anime grant receipt mismatch';end if;
 if p_job.operation='authority.grant' and p_result->>'status'='accepted' and p_result->>'hold_id' is distinct from p_job.payload->>'hold_id' then raise exception 'grant response mismatch';end if;
 if p_job.operation='customer.terms' and p_result->>'status'='accepted' then
  if (p_result->>'terms_id',p_result->>'revision',p_result->>'terms_hash') is distinct from (p_job.payload->>'terms_id',p_job.payload->>'revision',p_job.payload->>'terms_hash') then raise exception 'terms acknowledgement mismatch';end if;
  update loxada_hq.customer_terms set acknowledged_at=coalesce(acknowledged_at,clock_timestamp()) where id=(p_job.payload->>'terms_id')::uuid and terms_hash=p_result->>'terms_hash';
  if not found then raise exception 'terms publication missing';end if;
 end if;
 if p_job.operation='refund.routine_policy' and p_result->>'status'='accepted' then
  if (p_result->>'policy_id',p_result->>'approval_hash') is distinct from (p_job.payload->>'policy_id',p_job.payload->>'approval_hash') then raise exception 'routine policy acknowledgement mismatch';end if;
  update loxada_hq.routine_cancel_policy set acknowledged_at=coalesce(acknowledged_at,clock_timestamp()) where id=(p_job.payload->>'policy_id')::uuid and approval_hash=p_result->>'approval_hash';
  if not found then raise exception 'routine policy missing';end if;
 end if;
 if p_job.operation='refund.revoke_routine_policy' and p_result->>'status'='accepted' then
  if (p_result->>'policy_id',(p_result->>'revoked_at')::timestamptz,p_result->>'reason_hash') is distinct from (p_job.payload->>'policy_id',(p_job.payload->>'revoked_at')::timestamptz,p_job.payload->>'reason_hash') then raise exception 'routine revocation acknowledgement mismatch';end if;
  update loxada_hq.routine_cancel_policy set revocation_ack_at=coalesce(revocation_ack_at,clock_timestamp()) where id=(p_job.payload->>'policy_id')::uuid and revoked_at=(p_result->>'revoked_at')::timestamptz;
  if not found then raise exception 'routine policy missing';end if;
 end if;
 if p_job.operation='refund.grant' and p_result->>'status'='accepted' and p_result->>'authority_id' is distinct from p_job.payload->>'authority_id' then raise exception 'refund grant response mismatch';end if;
 if p_job.operation='refund.delegation' and p_result->>'status'='accepted' and p_result->>'delegation_id' is distinct from p_job.payload->>'delegation_id' then raise exception 'delegation response mismatch';end if;
 if p_job.operation='refund.revoke_delegation' and p_result->>'status'='accepted' then
  if (p_result->>'delegation_id',(p_result->>'revoked_at')::timestamptz,p_result->>'reason_hash') is distinct from (p_job.payload->>'delegation_id',(p_job.payload->>'revoked_at')::timestamptz,p_job.payload->>'reason_hash') then raise exception 'revocation receipt mismatch';end if;
  update loxada_hq.finance_review_delegation set revocation_ack_at=coalesce(revocation_ack_at,clock_timestamp()) where id=(p_job.payload->>'delegation_id')::uuid and revoked_at=(p_result->>'revoked_at')::timestamptz;
  if not found then raise exception 'revocation receipt missing source';end if;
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
end$function$;

revoke all on function loxada_link.receive_anime_refund_request(text,jsonb),loxada_link.receive_anime_refund_terminal(text,jsonb),
 loxada_link.receive_anime_termination_request(text,jsonb),loxada_hq.decide_anime_termination(uuid,text,jsonb),
 loxada_hq.record_anime_termination_outcome(jsonb,jsonb),public.hq_anime_exceptional_command(text,jsonb),
 public.hq_anime_exceptional_workspace() from public,anon,authenticated,service_role;
grant execute on function public.hq_anime_exceptional_command(text,jsonb),public.hq_anime_exceptional_workspace() to authenticated;

update loxada_link.peer_key
set capabilities=array(select distinct x from unnest(capabilities || array['anime.refund.delegation','anime.refund.grant','anime.refund.no_grant','anime.termination.decision']::text[]) x order by x)
where peer='anime-v3-classroom' and direction='send' and enabled;
update loxada_link.peer_key
set capabilities=array(select distinct x from unnest(capabilities || array['anime.refund.request','anime.refund.terminal','anime.termination.request']::text[]) x order by x)
where peer='anime-v3-classroom' and direction='receive' and enabled;
