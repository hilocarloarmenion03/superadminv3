alter table loxada_hq.routine_cancel_policy add column customer_terms_id uuid references loxada_hq.customer_terms(id);
CREATE OR REPLACE FUNCTION public.hq_refund_command(p_action text, p_data jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
declare actor uuid;k uuid;d loxada_hq.finance_review_delegation;r loxada_hq.refund_request;a loxada_hq.refund_authority;expiry timestamptz;stamp timestamptz:=clock_timestamp();ev text;staff uuid;t loxada_hq.customer_terms;policy_id uuid;
begin
 actor:=loxada_hq.executive_actor();
 if jsonb_typeof(p_data) is distinct from 'object' or length(p_data::text)>12000 then raise exception 'invalid input';end if;
 k:=(p_data->>'key')::uuid;
 if p_action='publish_customer_terms' then return loxada_hq.publish_customer_terms(actor,p_data);
 elsif p_action='publish_routine_cancel' then
 select * into strict t from loxada_hq.customer_terms where id=(p_data->>'customer_terms_id')::uuid and acknowledged_at is not null and sales_allowed and routine_cancel_window is not null;
 policy_id:=loxada_hq.manage_routine_cancel(actor,p_action,p_data||jsonb_build_object('window_minutes',t.routine_cancel_window,'public_terms',t.sections->>'cancellation'));
 update loxada_hq.routine_cancel_policy set customer_terms_id=t.id where id=policy_id and (customer_terms_id is null or customer_terms_id=t.id);
 if not found then raise exception 'authority terms version conflict';end if;return policy_id;
 elsif p_action='revoke_routine_cancel' then return loxada_hq.manage_routine_cancel(actor,p_action,p_data);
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
end$function$;;
