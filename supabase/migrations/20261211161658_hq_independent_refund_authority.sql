-- P10/I03. Executive delegation, exact refund decisions and terminal proof.
create table loxada_hq.finance_review_delegation(
 id uuid primary key,staff_key uuid not null,evidence text not null check(length(trim(evidence)) between 1 and 1000),valid_until timestamptz not null,
 granted_by uuid not null references loxada_hq.account(id),granted_at timestamptz not null default clock_timestamp(),revoked_at timestamptz,
 check(valid_until>granted_at));
create table loxada_hq.refund_request(
 id uuid primary key,request jsonb not null,amount_minor bigint not null check(amount_minor>0),evidence_hash text not null,
 delegation_id uuid not null references loxada_hq.finance_review_delegation(id),received_at timestamptz not null default clock_timestamp());
create table loxada_hq.refund_authority(
 id uuid primary key,request_id uuid not null unique references loxada_hq.refund_request(id),approved_by uuid not null references loxada_hq.account(id),
 granted_at timestamptz not null,expires_at timestamptz not null,terminal jsonb,terminal_at timestamptz,
 check(expires_at>granted_at),check((terminal is null)=(terminal_at is null)));
alter table loxada_hq.finance_review_delegation enable row level security;
alter table loxada_hq.refund_request enable row level security;
alter table loxada_hq.refund_authority enable row level security;
revoke all on loxada_hq.finance_review_delegation,loxada_hq.refund_request,loxada_hq.refund_authority from public,anon,authenticated,service_role;
create function loxada_link.receive_refund_request(p_peer text,p jsonb) returns jsonb language plpgsql set search_path=pg_catalog as $$
declare r loxada_hq.refund_request;d loxada_hq.finance_review_delegation;k uuid;amt bigint;
begin
 if p_peer<>'merch-v3-classroom' or jsonb_typeof(p) is distinct from 'object' or (select count(*) from jsonb_object_keys(p))<>11 or not(p ?& array['proposal_id','case_id','line_id','charge_id','obligation_id','amount_minor','currency','evidence_hash','proposer','reviewer','delegation_id']) or p->>'currency' is distinct from 'PHP' or coalesce(p->>'evidence_hash','') !~ '^[a-f0-9]{64}$' or coalesce(p->>'amount_minor','') !~ '^[1-9][0-9]{0,17}$' or (p->>'proposer')::uuid is not distinct from (p->>'reviewer')::uuid then raise exception 'invalid refund request';end if;
 k:=(p->>'proposal_id')::uuid;amt:=(p->>'amount_minor')::bigint;
 if (p->>'case_id')::uuid is null or (p->>'line_id')::uuid is null or (p->>'charge_id')::uuid is null or (p->>'obligation_id')::uuid is null then raise exception 'missing reference';end if;
 select * into r from loxada_hq.refund_request where id=k for update;
 if found then if r.request is distinct from p then raise exception 'refund request conflict';end if;return jsonb_build_object('status','accepted','proposal_id',k);end if;
 select * into strict d from loxada_hq.finance_review_delegation where id=(p->>'delegation_id')::uuid and staff_key=(p->>'reviewer')::uuid and revoked_at is null and valid_until>clock_timestamp() for share;
 insert into loxada_hq.refund_request(id,request,amount_minor,evidence_hash,delegation_id) values(k,p,amt,p->>'evidence_hash',d.id);
 return jsonb_build_object('status','accepted','proposal_id',k);
end$$;
create function loxada_link.receive_refund_terminal(p_peer text,p jsonb) returns jsonb language plpgsql set search_path=pg_catalog as $$
declare a loxada_hq.refund_authority;r loxada_hq.refund_request;
begin
 if p_peer<>'merch-v3-classroom' or jsonb_typeof(p) is distinct from 'object' or (select count(*) from jsonb_object_keys(p))<>7 or not(p ?& array['authority_id','proposal_id','evidence_hash','amount_minor','currency','disposition','operation_id']) or p->>'disposition' not in('consumed','never_consumed') then raise exception 'invalid refund terminal';end if;
 select * into strict a from loxada_hq.refund_authority where id=(p->>'authority_id')::uuid for update;
 select * into strict r from loxada_hq.refund_request where id=a.request_id;
 if (r.id,r.evidence_hash,r.amount_minor::text,'PHP'::text) is distinct from ((p->>'proposal_id')::uuid,p->>'evidence_hash',p->>'amount_minor',p->>'currency') or (p->>'disposition'='consumed' and (p->>'operation_id')::uuid is null) or (p->>'disposition'='never_consumed' and p->>'operation_id' is not null) then raise exception 'refund terminal scope mismatch';end if;
 if a.terminal is not null and a.terminal is distinct from p then raise exception 'refund terminal conflict';end if;
 update loxada_hq.refund_authority set terminal=p,terminal_at=coalesce(terminal_at,clock_timestamp()) where id=a.id;
 return jsonb_build_object('status','accepted','authority_id',a.id,'disposition',p->>'disposition');
end$$;
create function public.hq_refund_command(p_action text,p_data jsonb) returns uuid language plpgsql security definer set search_path=pg_catalog as $$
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
end$$;
create function public.hq_refund_workspace() returns jsonb language plpgsql security definer set search_path=pg_catalog as $$
begin
 perform loxada_hq.executive_actor();
 return jsonb_build_object('delegations',coalesce((select jsonb_agg(to_jsonb(d) order by granted_at desc) from (select * from loxada_hq.finance_review_delegation order by granted_at desc limit 100) d),'[]'),'requests',coalesce((select jsonb_agg(to_jsonb(x) order by received_at desc) from (select r.id,r.request,r.amount_minor,r.evidence_hash,r.received_at,a.id authority_id,a.expires_at,a.terminal from loxada_hq.refund_request r left join loxada_hq.refund_authority a on a.request_id=r.id order by r.received_at desc limit 100) x),'[]'));
end$$;
revoke all on function loxada_link.receive_refund_request(text,jsonb),loxada_link.receive_refund_terminal(text,jsonb),public.hq_refund_command(text,jsonb),public.hq_refund_workspace() from public,anon,authenticated,service_role;
grant execute on function public.hq_refund_command(text,jsonb),public.hq_refund_workspace() to authenticated;
update loxada_link.peer_key set capabilities=capabilities||array['refund.request','refund.terminal'] where peer='merch-v3-classroom' and direction='receive' and enabled;
update loxada_link.peer_key set capabilities=capabilities||array['refund.delegation','refund.grant'] where peer='merch-v3-classroom' and direction='send' and enabled;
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
 when 'refund.request' then return loxada_link.receive_refund_request(p_peer,p_payload);
 when 'refund.terminal' then return loxada_link.receive_refund_terminal(p_peer,p_payload);
 else null;end case;
 end if;raise exception 'operation unavailable' using errcode='22023';
end$function$
;;
