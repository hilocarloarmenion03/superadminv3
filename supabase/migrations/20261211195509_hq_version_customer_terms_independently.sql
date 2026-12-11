-- P09/P10: customer obligations are immutable accepted terms, not a spending authority.
create table loxada_hq.customer_terms(
 id uuid primary key, revision integer not null unique check(revision>0),
 sections jsonb not null, routine_cancel_window integer check(routine_cancel_window>0),
 sales_allowed boolean not null, approval_evidence text not null check(length(trim(approval_evidence)) between 1 and 2000),
 approved_by uuid not null references loxada_hq.account(id),approved_at timestamptz not null default clock_timestamp(),
 terms_hash text not null check(terms_hash ~ '^[0-9a-f]{64}$'), acknowledged_at timestamptz);
alter table loxada_hq.customer_terms enable row level security;
revoke all on loxada_hq.customer_terms from public,anon,authenticated,service_role;
create function loxada_hq.valid_customer_terms(p jsonb) returns boolean language sql immutable set search_path=pg_catalog as $$
 select case when jsonb_typeof(p)='object' then (select count(*)=6 and bool_and(key in('cancellation','returns','replacements','refunds','delivery','warranty') and jsonb_typeof(value)='string' and length(trim(value#>>'{}')) between 1 and 1000) from jsonb_each(p)) else false end
$$;
create function loxada_hq.publish_customer_terms(p_actor uuid,p_data jsonb) returns uuid language plpgsql set search_path=pg_catalog as $$
declare k uuid;s jsonb;w integer;allowed boolean;ev text;r integer;old loxada_hq.customer_terms;payload jsonb;h text;
begin
 perform 1 from loxada_hq.account where id=p_actor and active and role='executive' for update;if not found then raise exception 'Executive required' using errcode='42501';end if;
 k:=(p_data->>'key')::uuid;w:=nullif(p_data->>'routine_cancel_window','')::integer;allowed:=(p_data->>'sales_allowed')::boolean;ev:=trim(p_data->>'evidence');s:=p_data->'sections';
 if k is null or not coalesce(loxada_hq.valid_customer_terms(s),false) or (w is not null and w<=0) or allowed is null or coalesce(length(ev),0) not between 1 and 2000 then raise exception 'approved complete customer terms required';end if;
 select * into old from loxada_hq.customer_terms where id=k;
 if found then if (old.sections,old.routine_cancel_window,old.sales_allowed,old.approval_evidence,old.approved_by) is distinct from (s,w,allowed,ev,p_actor) then raise exception 'terms replay conflict';end if;return k;end if;
 perform pg_advisory_xact_lock(80451331);
 if exists(select 1 from loxada_hq.customer_terms where acknowledged_at is null) then raise exception 'prior publication awaiting acknowledgement';end if;
 select coalesce(max(revision),0)+1 into r from loxada_hq.customer_terms;
 payload:=jsonb_build_object('terms_id',k,'revision',r,'sections',s,'routine_cancel_window',w,'sales_allowed',allowed);
 h:=encode(sha256(convert_to(payload::text,'UTF8')),'hex');
 insert into loxada_hq.customer_terms(id,revision,sections,routine_cancel_window,sales_allowed,approval_evidence,approved_by,terms_hash) values(k,r,s,w,allowed,ev,p_actor,h);
 perform loxada_link.enqueue('merch-v3-classroom','customer.terms',k::text,payload||jsonb_build_object('terms_hash',h));
 return k;
end$$;
revoke all on function loxada_hq.valid_customer_terms(jsonb),loxada_hq.publish_customer_terms(uuid,jsonb) from public,anon,authenticated,service_role;
update loxada_link.peer_key set capabilities=array(select distinct c from unnest(capabilities||array['customer.terms']) c) where peer='merch-v3-classroom' and direction='send' and enabled;
CREATE OR REPLACE FUNCTION public.hq_refund_command(p_action text, p_data jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
declare actor uuid;k uuid;d loxada_hq.finance_review_delegation;r loxada_hq.refund_request;a loxada_hq.refund_authority;expiry timestamptz;stamp timestamptz:=clock_timestamp();ev text;staff uuid;
begin
 actor:=loxada_hq.executive_actor();
 if jsonb_typeof(p_data) is distinct from 'object' or length(p_data::text)>12000 then raise exception 'invalid input';end if;
 k:=(p_data->>'key')::uuid;
 if p_action='publish_customer_terms' then return loxada_hq.publish_customer_terms(actor,p_data);
 elsif p_action in('publish_routine_cancel','revoke_routine_cancel') then return loxada_hq.manage_routine_cancel(actor,p_action,p_data);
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
 return jsonb_build_object('customer_terms',coalesce((select jsonb_agg(to_jsonb(t) order by revision desc) from (select * from loxada_hq.customer_terms order by revision desc limit 20)t),'[]'),'routine_policies',coalesce((select jsonb_agg(to_jsonb(x) order by valid_from desc) from (select p.*,coalesce((select sum(amount_minor) from loxada_hq.routine_cancel_usage where policy_id=p.id),0) reported_used_minor,(select count(*) from loxada_hq.routine_cancel_usage where policy_id=p.id and revocation_overlap) overlap_count from loxada_hq.routine_cancel_policy p order by valid_from desc limit 100)x),'[]'),'delegations',coalesce((select jsonb_agg(to_jsonb(d) order by granted_at desc) from (select * from loxada_hq.finance_review_delegation order by granted_at desc limit 100) d),'[]'),'requests',coalesce((select jsonb_agg(to_jsonb(x) order by received_at desc) from (select r.id,r.request,r.amount_minor,r.evidence_hash,r.received_at,a.id authority_id,a.expires_at,a.terminal from loxada_hq.refund_request r left join loxada_hq.refund_authority a on a.request_id=r.id order by r.received_at desc limit 100) x),'[]'));
end$function$;
CREATE OR REPLACE FUNCTION loxada_link.on_result(p_job loxada_link.job, p_result jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
begin
 if p_job.operation='ping' and p_result->>'status'='accepted' and p_result->>'peer' is distinct from p_job.peer then raise exception 'peer response mismatch';end if;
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
 if (p_result->>'delegation_id', (p_result->>'revoked_at')::timestamptz,p_result->>'reason_hash') is distinct from (p_job.payload->>'delegation_id',(p_job.payload->>'revoked_at')::timestamptz,p_job.payload->>'reason_hash') then raise exception 'revocation receipt mismatch';end if;
 update loxada_hq.finance_review_delegation set revocation_ack_at=coalesce(revocation_ack_at,clock_timestamp()) where id=(p_job.payload->>'delegation_id')::uuid and revoked_at=(p_job.payload->>'revoked_at')::timestamptz;
 if not found then raise exception 'revocation receipt missing source';end if;
 end if;
end $function$;;
