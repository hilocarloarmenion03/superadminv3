alter table loxada_hq.finance_review_delegation add column revocation_reason text,add column revoked_by uuid references loxada_hq.account(id),add column revocation_ack_at timestamptz,add constraint revocation_evidence_consistent check((revoked_at is null and revocation_reason is null and revoked_by is null and revocation_ack_at is null) or (revoked_at is not null and revoked_by is not null and length(trim(revocation_reason)) between 1 and 1000));
update loxada_link.peer_key set capabilities=array_append(capabilities,'refund.revoke_delegation') where peer='merch-v3-classroom' and direction='send' and enabled and not('refund.revoke_delegation'=any(capabilities));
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
 if p_action='delegate_reviewer' then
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
CREATE OR REPLACE FUNCTION loxada_link.on_result(p_job loxada_link.job, p_result jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
begin
 if p_job.operation='ping' and p_result->>'status'='accepted' and p_result->>'peer' is distinct from p_job.peer then raise exception 'peer response mismatch';end if;
 if p_job.operation='authority.grant' and p_result->>'status'='accepted' and p_result->>'hold_id' is distinct from p_job.payload->>'hold_id' then raise exception 'grant response mismatch';end if;
 if p_job.operation='refund.grant' and p_result->>'status'='accepted' and p_result->>'authority_id' is distinct from p_job.payload->>'authority_id' then raise exception 'refund grant response mismatch';end if;
 if p_job.operation='refund.delegation' and p_result->>'status'='accepted' and p_result->>'delegation_id' is distinct from p_job.payload->>'delegation_id' then raise exception 'delegation response mismatch';end if;
 if p_job.operation='refund.revoke_delegation' and p_result->>'status'='accepted' then
 if (p_result->>'delegation_id', (p_result->>'revoked_at')::timestamptz,p_result->>'reason_hash') is distinct from (p_job.payload->>'delegation_id',(p_job.payload->>'revoked_at')::timestamptz,p_job.payload->>'reason_hash') then raise exception 'revocation receipt mismatch';end if;
 update loxada_hq.finance_review_delegation set revocation_ack_at=coalesce(revocation_ack_at,clock_timestamp()) where id=(p_job.payload->>'delegation_id')::uuid and revoked_at=(p_job.payload->>'revoked_at')::timestamptz;
 if not found then raise exception 'revocation receipt missing source';end if;
 end if;
end $function$;;
