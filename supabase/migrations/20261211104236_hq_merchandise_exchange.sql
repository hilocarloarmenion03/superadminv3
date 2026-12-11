-- HQ receives only exact Merchandise domain evidence, not remote arbitrary SQL.
create table loxada_link.event_quarantine (
 source_namespace text not null,event_id text not null,body_hash bytea not null,
 envelope jsonb not null,error_code text not null,recorded_at timestamptz not null default clock_timestamp(),
 primary key(source_namespace,event_id,body_hash)
);
alter table loxada_link.event_quarantine enable row level security;
revoke all on loxada_link.event_quarantine from public,anon,authenticated,service_role;
insert into loxada_dw.source_registry(namespace,environment,department,enabled) values('merch-v3-classroom','classroom','merchandise',true) on conflict(namespace) do nothing;
create function loxada_link.receive_event(p_peer text,p_event jsonb) returns jsonb language plpgsql security invoker set search_path=pg_catalog as $$
declare sid bigint; iid bigint; eid text; code text;
begin
 if p_peer<>'merch-v3-classroom' or p_event->>'source_namespace' is distinct from p_peer then raise exception 'source mismatch'; end if;
 select source_id into strict sid from loxada_dw.source_registry where namespace=p_peer and environment='classroom' and department='merchandise' and enabled;
 eid:=left(coalesce(p_event->>'event_id','missing'),128);
 begin
  iid:=loxada_dw.stage_event(sid,p_event);
  begin
   perform loxada_dw.apply_event(iid);
  exception when sqlstate '55000' then
   return jsonb_build_object('status','staged','event_id',eid,'receipt_key',iid::text);
  end;
  return jsonb_build_object('status','accepted','event_id',eid,'receipt_key',iid::text);
 exception when others then
  code:=sqlstate;
  insert into loxada_link.event_quarantine(source_namespace,event_id,body_hash,envelope,error_code) values(p_peer,eid,sha256(convert_to(p_event::text,'UTF8')),p_event,code) on conflict do nothing;
  return jsonb_build_object('status','rejected','event_id',eid,'receipt_key','quarantine:'||encode(sha256(convert_to(p_event::text,'UTF8')),'hex'));
 end;
end $$;
create function loxada_link.receive_intent(p_peer text,p jsonb) returns jsonb language plpgsql security invoker set search_path=pg_catalog as $$
declare i loxada_hq.procurement_intent%rowtype; rid uuid; qty bigint; cost bigint; ver integer; sup uuid; sku uuid; source_id uuid; k text;
begin
 if p_peer<>'merch-v3-classroom' or (select count(*) from jsonb_object_keys(p))<>8 or not(p ?& array['intent_id','version','supplier_id','sku_id','quantity','unit_cost_minor','currency','evidence_hash']) or p->>'currency' is distinct from 'PHP' or coalesce(p->>'evidence_hash','')!~'^[0-9a-f]{64}$' then raise exception 'bad intent';end if;
 foreach k in array array['quantity','unit_cost_minor'] loop if jsonb_typeof(p->k) is distinct from 'string' or coalesce(p->>k,'')!~'^[1-9][0-9]{0,18}$' then raise exception 'bad amount';end if;end loop;
 source_id:=(p->>'intent_id')::uuid;ver:=(p->>'version')::integer;sup:=(p->>'supplier_id')::uuid;sku:=(p->>'sku_id')::uuid;qty:=(p->>'quantity')::bigint;cost:=(p->>'unit_cost_minor')::bigint;
 insert into loxada_hq.procurement_intent(source_namespace,source_intent_id,source_version,supplier_key,sku_key,quantity,unit_cost_minor,currency,evidence_hash) values(p_peer,source_id,ver,sup,sku,qty,cost,'PHP',p->>'evidence_hash') on conflict(source_namespace,source_intent_id,source_version) do nothing returning id into rid;
 if rid is null then
  select * into strict i from loxada_hq.procurement_intent where source_namespace=p_peer and source_intent_id=source_id and source_version=ver;
  if (i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.currency,i.evidence_hash) is distinct from (sup,sku,qty,cost,'PHP'::text,p->>'evidence_hash') then raise exception 'intent conflict';end if;
  rid:=i.id;
 end if;
 return jsonb_build_object('status','accepted','intent_id',source_id,'hq_intent_id',rid);
end $$;
create function loxada_link.queue_grant(p_hold uuid) returns uuid language plpgsql security invoker set search_path=pg_catalog as $$
declare h loxada_hq.authority_hold%rowtype;i loxada_hq.procurement_intent%rowtype;
begin
 select * into strict h from loxada_hq.authority_hold where id=p_hold for share;
 select * into strict i from loxada_hq.procurement_intent where id=h.intent_id;
 if h.state<>'reserved' or h.amount_minor<>i.amount_minor or i.source_namespace<>'merch-v3-classroom' then raise exception 'grant unavailable';end if;
 return loxada_link.enqueue(i.source_namespace,'authority.grant',h.id::text,jsonb_build_object('hold_id',h.id,'intent_id',i.source_intent_id,'version',i.source_version,'supplier_id',i.supplier_key,'sku_id',i.sku_key,'quantity',i.quantity::text,'unit_cost_minor',i.unit_cost_minor::text,'amount_minor',h.amount_minor::text,'currency',i.currency,'evidence_hash',i.evidence_hash,'granted_at',h.granted_at,'expires_at',h.expires_at));
end $$;
create function loxada_link.queue_grant_after_hold() returns trigger language plpgsql security invoker set search_path=pg_catalog as $$
begin perform loxada_link.queue_grant(new.id); return new; end $$;
create trigger queue_authority_grant after insert on loxada_hq.authority_hold for each row execute function loxada_link.queue_grant_after_hold();
create function loxada_link.receive_terminal(p_peer text,p jsonb) returns jsonb language plpgsql security invoker set search_path=pg_catalog as $$
declare result text;
begin
 if p_peer<>'merch-v3-classroom' or (select count(*) from jsonb_object_keys(p))<>8 or not(p ?& array['hold_id','intent_id','version','evidence_hash','terminal_key','disposition','commitment_id','terminal_at']) then raise exception 'bad terminal';end if;
 result:=loxada_hq.reconcile_terminal((p->>'hold_id')::uuid,p_peer,(p->>'intent_id')::uuid,(p->>'version')::integer,p->>'evidence_hash',p->>'terminal_key',p->>'disposition',(p->>'commitment_id')::uuid,(p->>'terminal_at')::timestamptz);
 return jsonb_build_object('status','accepted','hold_id',p->>'hold_id','disposition',result);
end $$;
create or replace function loxada_link.dispatch(p_peer text,p_operation text,p_payload jsonb) returns jsonb language plpgsql security invoker set search_path=pg_catalog as $$
begin
 if p_operation='ping' and p_payload='{}'::jsonb then return jsonb_build_object('status','accepted','peer',loxada_link.identity());end if;
 if p_peer='merch-v3-classroom' then
  case p_operation
   when 'warehouse.event' then return loxada_link.receive_event(p_peer,p_payload);
   when 'authority.intent' then return loxada_link.receive_intent(p_peer,p_payload);
   when 'authority.terminal' then return loxada_link.receive_terminal(p_peer,p_payload);
   else null;
  end case;
 end if;
 raise exception 'operation unavailable' using errcode='22023';
end $$;
create or replace function loxada_link.on_result(p_job loxada_link.job,p_result jsonb) returns void language plpgsql security invoker set search_path=pg_catalog as $$
begin
 if p_job.operation='ping' and p_result->>'status'='accepted' and p_result->>'peer' is distinct from p_job.peer then raise exception 'peer response mismatch';end if;
 if p_job.operation='authority.grant' and p_result->>'status'='accepted' and p_result->>'hold_id' is distinct from p_job.payload->>'hold_id' then raise exception 'grant response mismatch';end if;
end $$;
revoke all on all functions in schema loxada_link from public,anon,authenticated,service_role;
grant execute on function loxada_link.receive(text,text) to anon;
grant execute on function loxada_link.operator_ping(text),loxada_link.operator_prepare(),loxada_link.operator_finish(uuid,text,text),loxada_link.operator_status() to authenticated;
update loxada_link.peer_key set capabilities=case when direction='send' then array['ping','authority.grant'] else array['ping','authority.intent','authority.terminal','warehouse.event'] end where peer='merch-v3-classroom';
