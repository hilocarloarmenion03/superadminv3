-- Private HQ one-use authority reservation core. No external endpoint or runtime grants.
create schema loxada_hq;
revoke all on schema loxada_hq from public,anon,authenticated,service_role;
create table loxada_hq.account (
 id uuid primary key default gen_random_uuid(), auth_id uuid not null unique references auth.users(id),
 role text not null check(role in ('executive','technical_administrator')),
 display_name text not null check(length(trim(display_name))>0), active boolean not null default true
);
create table loxada_hq.budget (
 id uuid primary key default gen_random_uuid(), department text not null check(department in ('merchandise','mangalightnovel','anime')),
 label text not null check(length(trim(label))>0), currency text not null check(currency='PHP'),
 limit_minor bigint not null check(limit_minor>0), approved_by uuid not null references loxada_hq.account(id),
 valid_from timestamptz not null,valid_to timestamptz not null,check(valid_to>valid_from)
);
-- Initial exact Merchandise procurement intent. Trusted staging only, not yet authenticated transport.
create table loxada_hq.procurement_intent (
 id uuid primary key default gen_random_uuid(), source_namespace text not null check(length(source_namespace) between 1 and 128),
 source_intent_id uuid not null, source_version integer not null check(source_version>0), supplier_key uuid not null, sku_key uuid not null,
 quantity bigint not null check(quantity>0), unit_cost_minor bigint not null check(unit_cost_minor>0),
 amount_minor bigint generated always as (quantity*unit_cost_minor) stored,
 currency text not null check(currency='PHP'),evidence_hash text not null check(evidence_hash ~ '^[0-9a-f]{64}$'),
 created_at timestamptz not null default now(),unique(source_namespace,source_intent_id,source_version)
);
create table loxada_hq.authority_hold (
 id uuid primary key default gen_random_uuid(), budget_id uuid not null references loxada_hq.budget(id),
 intent_id uuid not null unique references loxada_hq.procurement_intent(id),
 approved_by uuid not null references loxada_hq.account(id),operation_key text not null check(length(operation_key) between 1 and 128),
 amount_minor bigint not null check(amount_minor>0),granted_at timestamptz not null default now(),expires_at timestamptz not null,
 state text not null default 'reserved' check(state in ('reserved','bound','released')),
 unique(approved_by,operation_key),check(expires_at>granted_at)
);
create table loxada_hq.terminal_receipt (
 hold_id uuid primary key references loxada_hq.authority_hold(id), terminal_key text not null unique check(length(terminal_key) between 1 and 128),
 disposition text not null check(disposition in ('bound','never_bound')),
 commitment_key uuid, source_terminal_at timestamptz not null, received_at timestamptz not null default now(),
 check((disposition='bound' and commitment_key is not null) or (disposition='never_bound' and commitment_key is null))
);
create index active_exposure_by_budget on loxada_hq.authority_hold(budget_id) where state in ('reserved','bound');
create function loxada_hq.reserve_procurement(p_actor uuid,p_budget uuid,p_intent uuid,p_operation text,p_expiry timestamptz) returns uuid
language plpgsql security invoker set search_path=pg_catalog,loxada_hq as $$
declare b loxada_hq.budget%rowtype; i loxada_hq.procurement_intent%rowtype; h loxada_hq.authority_hold%rowtype; result uuid; occupied numeric;
begin
 perform 1 from loxada_hq.account where id=p_actor and active and role='executive' for update;
 if not found then raise exception 'executive authority required' using errcode='42501'; end if;
 select * into strict b from loxada_hq.budget where id=p_budget for update;
 select * into strict i from loxada_hq.procurement_intent where id=p_intent for update;
 select * into h from loxada_hq.authority_hold where approved_by=p_actor and operation_key=p_operation;
 if found then
  if (h.budget_id,h.intent_id,h.expires_at) is distinct from (p_budget,p_intent,p_expiry) then raise exception 'authorization key conflict'; end if;
  return h.id;
 end if;
 if b.department<>'merchandise' or i.source_namespace<>'merch-v3-classroom' or i.currency<>b.currency or b.valid_from>clock_timestamp() or b.valid_to<=clock_timestamp() or p_expiry<=clock_timestamp() or p_expiry>b.valid_to then raise exception 'authorization scope or time invalid'; end if;
 if exists(select 1 from loxada_hq.authority_hold where intent_id=p_intent) then raise exception 'intent already authorized'; end if;
 select coalesce(sum(amount_minor),0) into occupied from loxada_hq.authority_hold where budget_id=p_budget and state in ('reserved','bound');
 if occupied+i.amount_minor>b.limit_minor then raise exception 'insufficient budget'; end if;
 insert into loxada_hq.authority_hold(budget_id,intent_id,approved_by,operation_key,amount_minor,expires_at) values(p_budget,p_intent,p_actor,p_operation,i.amount_minor,p_expiry) returning id into result;
 return result;
end $$;
-- Only a future authenticated peer may invoke this. The proof itself is a trusted fixture in this initial slice.
create function loxada_hq.reconcile_terminal(p_hold uuid,p_source text,p_intent uuid,p_version integer,p_hash text,p_terminal text,p_disposition text,p_commitment uuid,p_at timestamptz) returns text
language plpgsql security invoker set search_path=pg_catalog,loxada_hq as $$
declare h loxada_hq.authority_hold%rowtype; i loxada_hq.procurement_intent%rowtype; r loxada_hq.terminal_receipt%rowtype; bid uuid; final_state text;
begin
 select budget_id into strict bid from loxada_hq.authority_hold where id=p_hold;
 perform 1 from loxada_hq.budget where id=bid for update;
 select * into strict h from loxada_hq.authority_hold where id=p_hold for update;
 select * into strict i from loxada_hq.procurement_intent where id=h.intent_id;
 if (i.source_namespace,i.source_intent_id,i.source_version,i.evidence_hash) is distinct from (p_source,p_intent,p_version,p_hash) then raise exception 'terminal scope mismatch'; end if;
 select * into r from loxada_hq.terminal_receipt where hold_id=p_hold;
 if found then
  if (r.terminal_key,r.disposition,r.commitment_key,r.source_terminal_at) is distinct from (p_terminal,p_disposition,p_commitment,p_at) then raise exception 'terminal conflict'; end if;
  return h.state;
 end if;
 if h.state<>'reserved' or p_at is null or p_at<h.granted_at or p_at>clock_timestamp() then raise exception 'invalid terminal evidence'; end if;
 if p_disposition='bound' and p_commitment is not null and p_at<=h.expires_at then final_state:='bound';
 elsif p_disposition='never_bound' and p_commitment is null then final_state:='released';
 else raise exception 'invalid terminal disposition'; end if;
 insert into loxada_hq.terminal_receipt values(p_hold,p_terminal,p_disposition,p_commitment,p_at,now());
 update loxada_hq.authority_hold set state=final_state where id=p_hold;
 return final_state;
end $$;
create view loxada_hq.budget_exposure with (security_invoker=true) as
 select b.id,b.limit_minor,
 coalesce(sum(h.amount_minor) filter(where h.state='reserved'),0) reserved_minor,
 coalesce(sum(h.amount_minor) filter(where h.state='bound'),0) bound_minor,
 b.limit_minor-coalesce(sum(h.amount_minor) filter(where h.state in ('reserved','bound')),0) available_minor
 from loxada_hq.budget b left join loxada_hq.authority_hold h on h.budget_id=b.id group by b.id,b.limit_minor;
do $$ declare t record; begin
 for t in select tablename from pg_tables where schemaname='loxada_hq' loop
 execute format('alter table loxada_hq.%I enable row level security',t.tablename);
 end loop;
end $$;
revoke all on all tables in schema loxada_hq from public,anon,authenticated,service_role;
revoke all on all functions in schema loxada_hq from public,anon,authenticated,service_role;
