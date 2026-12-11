create table loxada_hq.routine_cancel_policy(
 id uuid primary key,window_minutes integer not null check(window_minutes>0),per_order_minor bigint not null check(per_order_minor>0),limit_minor bigint not null check(limit_minor>=per_order_minor),
 public_terms text not null check(length(trim(public_terms)) between 1 and 4000),approval_evidence text not null check(length(trim(approval_evidence)) between 1 and 2000),
 approved_by uuid not null references loxada_hq.account(id),valid_from timestamptz not null,valid_until timestamptz not null,approval_hash text not null check(approval_hash ~ '^[0-9a-f]{64}$'),
 acknowledged_at timestamptz,revoked_at timestamptz,revoked_by uuid references loxada_hq.account(id),revocation_reason text,revocation_ack_at timestamptz,check(valid_until>valid_from),check((revoked_at is null)=(revoked_by is null)));
create table loxada_hq.routine_cancel_usage(
 policy_id uuid not null references loxada_hq.routine_cancel_policy(id),order_id uuid primary key,amount_minor bigint not null check(amount_minor>0),used_at timestamptz not null,received_at timestamptz not null default clock_timestamp(),revocation_overlap boolean not null);
alter table loxada_hq.routine_cancel_policy enable row level security;
alter table loxada_hq.routine_cancel_usage enable row level security;
revoke all on loxada_hq.routine_cancel_policy,loxada_hq.routine_cancel_usage from public,anon,authenticated,service_role;
create function loxada_hq.manage_routine_cancel(p_actor uuid,p_action text,p_data jsonb) returns uuid language plpgsql set search_path=pg_catalog as $$
declare p loxada_hq.routine_cancel_policy;k uuid;w integer;per_order bigint;lim bigint;terms text;ev text;vu timestamptz;stamp timestamptz:=clock_timestamp();h text;
begin
 perform 1 from loxada_hq.account where id=p_actor and active and role='executive' for update;
 if not found then raise exception 'executive required' using errcode='42501';end if;
 ev:=trim(p_data->>'evidence');if coalesce(length(ev),0) not between 1 and 2000 then raise exception 'approved policy evidence required';end if;
 if p_action='publish_routine_cancel' then
 k:=(p_data->>'key')::uuid;w:=(p_data->>'window_minutes')::integer;per_order:=(p_data->>'per_order_minor')::bigint;lim:=(p_data->>'limit_minor')::bigint;terms:=trim(p_data->>'public_terms');vu:=(p_data->>'expires_at')::timestamptz;
 if k is null or w is null or w<=0 or per_order is null or per_order<=0 or lim is null or lim<per_order or coalesce(length(terms),0) not between 1 and 4000 or vu is null or vu<=stamp then raise exception 'invalid approved terms or limits';end if;
 select * into p from loxada_hq.routine_cancel_policy where id=k;
 if found then if (p.window_minutes,p.per_order_minor,p.limit_minor,p.public_terms,p.approval_evidence,p.approved_by,p.valid_until) is distinct from (w,per_order,lim,terms,ev,p_actor,vu) then raise exception 'policy replay conflict';end if;return k;end if;
 perform pg_advisory_xact_lock(80451330);
 if exists(select 1 from loxada_hq.routine_cancel_policy where valid_until>stamp and (revoked_at is null or revocation_ack_at is null)) then raise exception 'current or unacknowledged prior policy';end if;
 h:=encode(sha256(convert_to(jsonb_build_object('policy_id',k,'window_minutes',w,'per_order_minor',per_order,'limit_minor',lim,'public_terms',terms,'approval_evidence',ev,'approved_by',p_actor,'valid_from',stamp,'valid_until',vu)::text,'UTF8')),'hex');
 insert into loxada_hq.routine_cancel_policy(id,window_minutes,per_order_minor,limit_minor,public_terms,approval_evidence,approved_by,valid_from,valid_until,approval_hash) values(k,w,per_order,lim,terms,ev,p_actor,stamp,vu,h);
 perform loxada_link.enqueue('merch-v3-classroom','refund.routine_policy',k::text,jsonb_build_object('policy_id',k,'window_minutes',w,'per_order_minor',per_order::text,'limit_minor',lim::text,'public_terms',terms,'valid_from',stamp,'valid_until',vu,'approval_hash',h));
 return k;
 elsif p_action='revoke_routine_cancel' then
 select * into strict p from loxada_hq.routine_cancel_policy where id=(p_data->>'id')::uuid for update;
 if p.revoked_at is not null then if p.revocation_reason is distinct from ev then raise exception 'revocation conflict';end if;return p.id;end if;
 update loxada_hq.routine_cancel_policy set revoked_at=stamp,revoked_by=p_actor,revocation_reason=ev where id=p.id;
 perform loxada_link.enqueue('merch-v3-classroom','refund.revoke_routine_policy',p.id::text,jsonb_build_object('policy_id',p.id,'revoked_at',stamp,'reason_hash',encode(sha256(convert_to(ev,'UTF8')),'hex')));
 return p.id;
 else raise exception 'invalid routine policy action';end if;
end$$;
revoke all on function loxada_hq.manage_routine_cancel(uuid,text,jsonb) from public,anon,authenticated,service_role;
create function loxada_link.receive_routine_cancel_usage(p_peer text,p jsonb) returns jsonb language plpgsql set search_path=pg_catalog as $$
declare policy loxada_hq.routine_cancel_policy;u loxada_hq.routine_cancel_usage;k uuid;order_key uuid;amt bigint;stamp timestamptz;
begin
 if p_peer<>'merch-v3-classroom' or jsonb_typeof(p) is distinct from 'object' or (select count(*) from jsonb_object_keys(p))<>6 or not(p ?& array['policy_id','order_id','amount_minor','currency','approval_hash','used_at']) or p->>'currency' is distinct from 'PHP' or coalesce(p->>'amount_minor','')!~'^[1-9][0-9]{0,18}$' then raise exception 'invalid routine usage';end if;
 k:=(p->>'policy_id')::uuid;order_key:=(p->>'order_id')::uuid;amt:=(p->>'amount_minor')::bigint;stamp:=(p->>'used_at')::timestamptz;
 select * into strict policy from loxada_hq.routine_cancel_policy where id=k for update;
 if policy.approval_hash is distinct from p->>'approval_hash' or order_key is null or stamp is null or stamp<policy.valid_from or stamp>=policy.valid_until or stamp>clock_timestamp()+interval '15 seconds' or amt>policy.per_order_minor then raise exception 'usage outside approved scope';end if;
 select * into u from loxada_hq.routine_cancel_usage where order_id=order_key;
 if found then if (u.policy_id,u.amount_minor,u.used_at) is distinct from (k,amt,stamp) then raise exception 'usage conflict';end if;
 else
 if amt+coalesce((select sum(amount_minor) from loxada_hq.routine_cancel_usage where policy_id=k),0)>policy.limit_minor then raise exception 'reported routine usage exceeds cap';end if;
 insert into loxada_hq.routine_cancel_usage(policy_id,order_id,amount_minor,used_at,revocation_overlap) values(k,order_key,amt,stamp,policy.revoked_at is not null and stamp>=policy.revoked_at);
 end if;
 return jsonb_build_object('status','accepted','policy_id',k,'order_id',order_key,'amount_minor',amt::text);
end$$;
revoke all on function loxada_link.receive_routine_cancel_usage(text,jsonb) from public,anon,authenticated,service_role;
update loxada_link.peer_key set capabilities=array(select distinct c from unnest(capabilities||array['refund.routine_policy','refund.revoke_routine_policy']) c) where peer='merch-v3-classroom' and direction='send' and enabled;
update loxada_link.peer_key set capabilities=array(select distinct c from unnest(capabilities||array['refund.routine_used']) c) where peer='merch-v3-classroom' and direction='receive' and enabled;
CREATE OR REPLACE FUNCTION public.hq_refund_command(p_action text, p_data jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
declare actor uuid;k uuid;d loxada_hq.finance_review_delegation;r loxada_hq.refund_request;a loxada_hq.refund_authority;expiry timestamptz;stamp timestamptz:=clock_timestamp();ev text;staff uuid;
begin
 actor:=loxada_hq.executive_actor();
 if jsonb_typeof(p_data) is distinct from 'object' or length(p_data::text)>8000 then raise exception 'invalid input';end if;
 k:=(p_data->>'key')::uuid;
 if p_action in('publish_routine_cancel','revoke_routine_cancel') then return loxada_hq.manage_routine_cancel(actor,p_action,p_data);
 elsif p_action='delegate_reviewer' then
  staff:=(p_data->>'staff')::uuid;ev:=trim(p_data->>'evidence');expiry:=(p_data->>'expires_at')::timestamptz;
  select * into d from loxada_hq.finance_review_delegation where id=k;
  if found then if (d.staff_key,d.evidence,d.valid_until,d.granted_by) is distinct from (staff,ev,expiry,actor) then raise exception 'delegation conflict';end if;return k;end if;
  if staff is null or expiry is null or expiry<=stamp or coalesce(length(ev),0) not between 1 and 1000 then raise exception 'qualification evidence and validity required';end if;
  insert into loxada_hq.finance_review_delegation(id,staff_key,evidence,valid_until,granted_by,granted_at) values(k,staff,ev,expiry,actor,stamp);
  perform loxada_link.enqueue('merch-v3-classroom','refund.delegation',k::text,jsonb_build_object('delegation_id',k,'staff_key',staff,'valid_until',expiry,'evidence_hash',encode(sha256(convert_to(ev,'UTF8')),'hex')));
  return k;
 elsif p_action='revoke_reviewer' then
  select * into strict d from loxada_hq.finance_review_delegation where id=(p_data->>'id')::uuid for update;
  ev:=trim(p_data->>'evidence');
  if coalesce(length(ev),0) not between 1 and 1000 then raise exception 'revocation reason required';end if;
  if d.revoked_at is not null then if d.revocation_reason is distinct from ev then raise exception 'revocation conflict';end if;return d.id;end if;
  update loxada_hq.finance_review_delegation set revoked_at=stamp,revocation_reason=ev,revoked_by=actor where id=d.id;
  perform loxada_link.enqueue('merch-v3-classroom','refund.revoke_delegation',d.id::text,jsonb_build_object('delegation_id',d.id,'revoked_at',stamp,'reason_hash',encode(sha256(convert_to(ev,'UTF8')),'hex')));
  return d.id;
 elsif p_action='authorize_refund' then
  select * into strict r from loxada_hq.refund_request where id=(p_data->>'id')::uuid for update;
  if r.evidence_hash is distinct from p_data->>'evidence_hash' or r.amount_minor::text is distinct from p_data->>'amount_minor' then raise exception 'request changed';end if;
  expiry:=(p_data->>'expires_at')::timestamptz;
  select * into a from loxada_hq.refund_authority where request_id=r.id;
  if found then if (a.id,a.approved_by,a.expires_at) is distinct from (k,actor,expiry) then raise exception 'authority conflict';end if;return k;end if;
  select * into strict d from loxada_hq.finance_review_delegation where id=r.delegation_id and revoked_at is null and valid_until>stamp for share;
  if expiry is null or expiry<=stamp or expiry>d.valid_until then raise exception 'invalid expiry';end if;
  insert into loxada_hq.refund_authority(id,request_id,approved_by,granted_at,expires_at) values(k,r.id,actor,stamp,expiry);
  perform loxada_link.enqueue('merch-v3-classroom','refund.grant',k::text,jsonb_build_object('authority_id',k,'proposal_id',r.id,'evidence_hash',r.evidence_hash,'amount_minor',r.amount_minor::text,'currency','PHP','expires_at',expiry));
  return k;
 else raise exception 'invalid action';end if;
end$function$;
CREATE OR REPLACE FUNCTION public.hq_refund_workspace()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
begin
 perform loxada_hq.executive_actor();
 return jsonb_build_object('routine_policies',coalesce((select jsonb_agg(to_jsonb(x) order by valid_from desc) from (select p.*,coalesce((select sum(amount_minor) from loxada_hq.routine_cancel_usage where policy_id=p.id),0) reported_used_minor,(select count(*) from loxada_hq.routine_cancel_usage where policy_id=p.id and revocation_overlap) overlap_count from loxada_hq.routine_cancel_policy p order by valid_from desc limit 100)x),'[]'),'delegations',coalesce((select jsonb_agg(to_jsonb(d) order by granted_at desc) from (select * from loxada_hq.finance_review_delegation order by granted_at desc limit 100) d),'[]'),'requests',coalesce((select jsonb_agg(to_jsonb(x) order by received_at desc) from (select r.id,r.request,r.amount_minor,r.evidence_hash,r.received_at,a.id authority_id,a.expires_at,a.terminal from loxada_hq.refund_request r left join loxada_hq.refund_authority a on a.request_id=r.id order by r.received_at desc limit 100) x),'[]'));
end$function$;
CREATE OR REPLACE FUNCTION loxada_link.dispatch(p_peer text, p_operation text, p_payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
begin
 if p_operation='ping' and p_payload='{}'::jsonb then return jsonb_build_object('status','accepted','peer',loxada_link.identity());end if;
 if p_peer='merch-v3-classroom' then
 case p_operation
 when 'warehouse.event' then return loxada_link.receive_event(p_peer,p_payload);
 when 'authority.intent' then return loxada_link.receive_intent(p_peer,p_payload);
 when 'authority.terminal' then return loxada_link.receive_terminal(p_peer,p_payload);
 when 'analytics.query' then return loxada_link.receive_merch_analytics(p_peer,p_payload);
 when 'warehouse.manifest' then return loxada_link.receive_merch_manifest(p_peer,p_payload);
 when 'refund.routine_used' then return loxada_link.receive_routine_cancel_usage(p_peer,p_payload);
 when 'refund.request' then return loxada_link.receive_refund_request(p_peer,p_payload);
 when 'refund.terminal' then return loxada_link.receive_refund_terminal(p_peer,p_payload);
 when 'warehouse.period' then return loxada_link.receive_period_revision(p_peer,p_payload);
 else null;end case;
 end if;raise exception 'operation unavailable' using errcode='22023';
end$function$;
CREATE OR REPLACE FUNCTION loxada_link.on_result(p_job loxada_link.job, p_result jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
begin
 if p_job.operation='ping' and p_result->>'status'='accepted' and p_result->>'peer' is distinct from p_job.peer then raise exception 'peer response mismatch';end if;
 if p_job.operation='authority.grant' and p_result->>'status'='accepted' and p_result->>'hold_id' is distinct from p_job.payload->>'hold_id' then raise exception 'grant response mismatch';end if;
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
 if (p_result->>'delegation_id', (p_result->>'revoked_at')::timestamptz,p_result->>'reason_hash') is distinct from (p_job.payload->>'delegation_id',(p_job.payload->>'revoked_at')::timestamptz,p_job.payload->>'reason_hash') then raise exception 'revocation receipt mismatch';end if;
 update loxada_hq.finance_review_delegation set revocation_ack_at=coalesce(revocation_ack_at,clock_timestamp()) where id=(p_job.payload->>'delegation_id')::uuid and revoked_at=(p_job.payload->>'revoked_at')::timestamptz;
 if not found then raise exception 'revocation receipt missing source';end if;
 end if;
end $function$;;
