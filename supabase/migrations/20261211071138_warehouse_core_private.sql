-- Clean-room Headquarters V3 private initial warehouse. No browser/runtime grants.
create schema loxada_dw;
revoke all on schema loxada_dw from public,anon,authenticated,service_role;
create table loxada_dw.source_registry (
 source_id bigint generated always as identity primary key, namespace text not null unique,
 environment text not null check(environment in ('classroom','local','ci')), department text not null check(department='merchandise'), enabled boolean not null default false
);
create table loxada_dw.inbox (
 id bigint generated always as identity primary key, source_id bigint not null references loxada_dw.source_registry,
 event_id text not null, effect_key text not null, event_type text not null, envelope jsonb not null,
 received_at timestamptz not null default now(), applied_at timestamptz, unique(source_id,event_id),unique(source_id,effect_key)
);
create table loxada_dw.dim_date (
 day date primary key, year_number integer not null, quarter_number integer not null, month_number integer not null
);
create table loxada_dw.dim_customer (
 customer_sk bigint generated always as identity primary key, source_id bigint not null references loxada_dw.source_registry,
 customer_key text not null, unique(source_id,customer_key)
);
create table loxada_dw.dim_sku (
 sku_sk bigint generated always as identity primary key, source_id bigint not null references loxada_dw.source_registry,
 sku_key text not null, unique(source_id,sku_key)
);
create table loxada_dw.dim_offer (
 offer_sk bigint generated always as identity primary key, source_id bigint not null references loxada_dw.source_registry,
 offer_key text not null, sku_sk bigint not null references loxada_dw.dim_sku, unique(source_id,offer_key)
);
create table loxada_dw.fact_order_line (
 inbox_id bigint primary key references loxada_dw.inbox, source_id bigint not null references loxada_dw.source_registry,
 order_line_key text not null, order_key text not null, day date not null references loxada_dw.dim_date,
 customer_sk bigint not null references loxada_dw.dim_customer, sku_sk bigint not null references loxada_dw.dim_sku,
 offer_sk bigint not null references loxada_dw.dim_offer, quantity bigint not null check(quantity>0),
 net_minor bigint not null check(net_minor>=0),currency text not null check(currency='PHP'),unique(source_id,order_line_key)
);
create table loxada_dw.fact_fulfilled_sale (
 inbox_id bigint primary key references loxada_dw.inbox, source_id bigint not null references loxada_dw.source_registry,
 shipment_line_key text not null, order_line_inbox_id bigint not null unique references loxada_dw.fact_order_line,
 day date not null references loxada_dw.dim_date, customer_sk bigint not null references loxada_dw.dim_customer,
 sku_sk bigint not null references loxada_dw.dim_sku, offer_sk bigint not null references loxada_dw.dim_offer,
 quantity bigint not null check(quantity>0),net_minor bigint not null check(net_minor>=0),currency text not null check(currency='PHP'),
 unique(source_id,shipment_line_key)
);
create table loxada_dw.fact_money (
 inbox_id bigint primary key references loxada_dw.inbox, source_id bigint not null references loxada_dw.source_registry,
 money_event_key text not null, provider_account_key text not null, provider_effect_id text not null,
 day date not null references loxada_dw.dim_date, kind text not null check(kind='charge'),
 signed_minor bigint not null check(signed_minor>0),currency text not null check(currency='PHP'),
 unique(source_id,money_event_key),unique(source_id,provider_account_key,provider_effect_id)
);
create index inbox_pending on loxada_dw.inbox(source_id,id) where applied_at is null;
create index order_day on loxada_dw.fact_order_line(source_id,day);
create index sale_day on loxada_dw.fact_fulfilled_sale(source_id,day);
create index money_day on loxada_dw.fact_money(source_id,day);
-- Owner-only staging entry point. p_source must be resolved by future authenticated adapter.
-- JSONB equivalence is the current replay comparison; signed raw bytes/digest and quarantine are pending.
create function loxada_dw.stage_event(p_source bigint,p_event jsonb) returns bigint
language plpgsql security invoker set search_path=pg_catalog,loxada_dw as $$
declare s loxada_dw.source_registry%rowtype; e loxada_dw.inbox%rowtype; result bigint; p jsonb; keys text[]; expected text[]; k text;
begin
 select * into strict s from loxada_dw.source_registry where source_id=p_source and enabled for share;
 if jsonb_typeof(p_event) is distinct from 'object' then raise exception 'invalid envelope'; end if;
 select array_agg(x order by x) into keys from jsonb_object_keys(p_event) x;
 expected:=array['contract_version','department','effect_key','entity_id','entity_type','entity_version','environment','event_id','event_type','occurred_at','payload','recorded_at','schema_version','source_namespace'];
 if keys is distinct from expected or p_event->'contract_version' is distinct from '1'::jsonb or p_event->'schema_version' is distinct from '1'::jsonb or p_event->'entity_version' is distinct from '1'::jsonb then raise exception 'unsupported envelope'; end if;
 if (p_event->>'source_namespace',p_event->>'environment',p_event->>'department') is distinct from (s.namespace,s.environment,s.department) then raise exception 'source mismatch'; end if;
 foreach k in array array['event_id','entity_id','effect_key'] loop
  if jsonb_typeof(p_event->k) is distinct from 'string' or coalesce(p_event->>k,'') !~ '^[A-Za-z0-9][A-Za-z0-9._:-]{0,127}$' then raise exception 'invalid event identity'; end if;
 end loop;
 foreach k in array array['occurred_at','recorded_at'] loop
  if jsonb_typeof(p_event->k) is distinct from 'string' or coalesce(p_event->>k,'') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{3}Z$' then raise exception 'invalid UTC event time'; end if;
  if to_char((p_event->>k)::timestamptz at time zone 'UTC','YYYY-MM-DD"T"HH24:MI:SS.MS"Z"') <> p_event->>k then raise exception 'invalid date'; end if;
 end loop;
 if (p_event->>'occurred_at')::timestamptz>(p_event->>'recorded_at')::timestamptz then raise exception 'invalid time order'; end if;
 p:=p_event->'payload';
 if jsonb_typeof(p) is distinct from 'object' then raise exception 'invalid payload'; end if;
 select array_agg(x order by x) into keys from jsonb_object_keys(p) x;
 case p_event->>'event_type'
 when 'order.line.accepted' then
  expected:=array['currency','customer_key','net_minor','offer_version_id','order_id','quantity','sku_id','unit'];
  if p_event->>'entity_type' is distinct from 'order_line' then raise exception 'wrong entity'; end if;
 when 'sale.line.fulfilled' then
  expected:=array['currency','net_minor','order_line_id','quantity','shipment_line_id','unit'];
  if p_event->>'entity_type' is distinct from 'fulfillment_line' or p->>'shipment_line_id' is distinct from p_event->>'entity_id' then raise exception 'wrong entity'; end if;
 when 'money.verified' then
  expected:=array['currency','kind','provider_account_key','provider_effect_id','signed_minor'];
  if p_event->>'entity_type' is distinct from 'money_event' or p->>'kind' is distinct from 'charge' then raise exception 'unsupported money event'; end if;
 else raise exception 'unknown event type';
 end case;
 if keys is distinct from expected or p->>'currency' is distinct from 'PHP' then raise exception 'invalid payload scope'; end if;
 foreach k in array expected loop
  if jsonb_typeof(p->k) is distinct from 'string' then raise exception 'payload field must be string'; end if;
  if k in ('quantity','net_minor','signed_minor') then
   if (p->>k) !~ '^(0|[1-9][0-9]{0,18})$' then raise exception 'invalid integer'; end if;
   if (p->>k)::bigint<0 or (k<>'net_minor' and (p->>k)::bigint=0) then raise exception 'invalid amount or quantity'; end if;
  elsif k='unit' then if p->>k<>'each' then raise exception 'invalid unit'; end if;
  elsif k not in ('currency','kind') and (p->>k) !~ '^[A-Za-z0-9][A-Za-z0-9._:-]{0,127}$' then raise exception 'invalid payload identity';
  end if;
 end loop;
 insert into loxada_dw.inbox(source_id,event_id,effect_key,event_type,envelope)
 values(p_source,p_event->>'event_id',p_event->>'effect_key',p_event->>'event_type',p_event)
 on conflict(source_id,event_id) do nothing returning id into result;
 if result is not null then return result; end if;
 select * into strict e from loxada_dw.inbox where source_id=p_source and event_id=p_event->>'event_id' for update;
 if e.envelope is distinct from p_event then raise exception 'conflicting event replay'; end if;
 return e.id;
end $$;
create function loxada_dw.apply_event(p_id bigint) returns boolean
language plpgsql security invoker set search_path=pg_catalog,loxada_dw as $$
declare e loxada_dw.inbox%rowtype; p jsonb; d date; ck bigint; sk bigint; ok bigint; line loxada_dw.fact_order_line%rowtype;
begin
 select * into strict e from loxada_dw.inbox where id=p_id for update;
 if e.applied_at is not null then return false; end if;
 p:=e.envelope->'payload';
 d:=((e.envelope->>'occurred_at')::timestamptz at time zone 'Asia/Manila')::date;
 insert into loxada_dw.dim_date values(d,extract(year from d),extract(quarter from d),extract(month from d)) on conflict(day) do nothing;
 case e.event_type
 when 'order.line.accepted' then
  insert into loxada_dw.dim_customer(source_id,customer_key) values(e.source_id,p->>'customer_key') on conflict do nothing;
  select customer_sk into strict ck from loxada_dw.dim_customer where source_id=e.source_id and customer_key=p->>'customer_key';
  insert into loxada_dw.dim_sku(source_id,sku_key) values(e.source_id,p->>'sku_id') on conflict do nothing;
  select sku_sk into strict sk from loxada_dw.dim_sku where source_id=e.source_id and sku_key=p->>'sku_id';
  insert into loxada_dw.dim_offer(source_id,offer_key,sku_sk) values(e.source_id,p->>'offer_version_id',sk) on conflict do nothing;
  select offer_sk into strict ok from loxada_dw.dim_offer where source_id=e.source_id and offer_key=p->>'offer_version_id' and sku_sk=sk;
  insert into loxada_dw.fact_order_line values(e.id,e.source_id,e.envelope->>'entity_id',p->>'order_id',d,ck,sk,ok,(p->>'quantity')::bigint,(p->>'net_minor')::bigint,'PHP');
 when 'sale.line.fulfilled' then
  select * into line from loxada_dw.fact_order_line where source_id=e.source_id and order_line_key=p->>'order_line_id';
  if not found then raise exception 'order dependency not applied' using errcode='55000'; end if;
  if (line.quantity,line.net_minor) is distinct from ((p->>'quantity')::bigint,(p->>'net_minor')::bigint) or d<line.day then raise exception 'fulfillment mismatch'; end if;
  insert into loxada_dw.fact_fulfilled_sale values(e.id,e.source_id,p->>'shipment_line_id',line.inbox_id,d,line.customer_sk,line.sku_sk,line.offer_sk,line.quantity,line.net_minor,'PHP');
 when 'money.verified' then
  insert into loxada_dw.fact_money values(e.id,e.source_id,e.envelope->>'entity_id',p->>'provider_account_key',p->>'provider_effect_id',d,p->>'kind',(p->>'signed_minor')::bigint,'PHP');
 else raise exception 'unknown event';
 end case;
 update loxada_dw.inbox set applied_at=now() where id=e.id;
 return true;
end $$;
-- Independent fact aggregates avoid cash/sales fanout. No published report revision yet.
create view loxada_dw.monthly_sales with (security_invoker=true) as
 select s.source_id,d.year_number,d.month_number,sum(s.net_minor) fulfilled_minor,sum(s.quantity) fulfilled_quantity,count(*) fulfilled_lines
 from loxada_dw.fact_fulfilled_sale s join loxada_dw.dim_date d on d.day=s.day group by s.source_id,d.year_number,d.month_number;
create view loxada_dw.monthly_cash with (security_invoker=true) as
 select m.source_id,d.year_number,d.month_number,sum(m.signed_minor) cash_minor,count(*) money_events
 from loxada_dw.fact_money m join loxada_dw.dim_date d on d.day=m.day group by m.source_id,d.year_number,d.month_number;
do $$ declare t record; begin
 for t in select tablename from pg_tables where schemaname='loxada_dw' loop
 execute format('alter table loxada_dw.%I enable row level security',t.tablename);
 end loop;
end $$;
revoke all on all tables in schema loxada_dw from public,anon,authenticated,service_role;
revoke all on all sequences in schema loxada_dw from public,anon,authenticated,service_role;
revoke all on all functions in schema loxada_dw from public,anon,authenticated,service_role;
