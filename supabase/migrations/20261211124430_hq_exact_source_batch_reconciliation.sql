-- Exact bounded source batch evidence; not a declaration of full-period completeness.
create table loxada_dw.source_batch(
 source_id bigint not null references loxada_dw.source_registry(source_id), batch_id uuid not null, manifest jsonb not null,
 fingerprint text not null, received_at timestamptz not null default clock_timestamp(), reconciled_at timestamptz,
 primary key(source_id,batch_id));
create table loxada_dw.source_batch_member(
 source_id bigint not null,batch_id uuid not null,event_id uuid not null,event_type text not null,payload_hash text not null,
 primary key(source_id,batch_id,event_id),unique(source_id,event_id),
 foreign key(source_id,batch_id) references loxada_dw.source_batch(source_id,batch_id));
alter table loxada_dw.source_batch enable row level security;
alter table loxada_dw.source_batch_member enable row level security;
revoke all on loxada_dw.source_batch,loxada_dw.source_batch_member from public,anon,authenticated,service_role;
create function loxada_link.receive_merch_manifest(p_peer text,p jsonb) returns jsonb language plpgsql set search_path=pg_catalog as $$
declare sid bigint;bid uuid;batch loxada_dw.source_batch;member jsonb;hash text;missing_count integer;conflicts integer;expected_count integer;
begin
 if p_peer<>'merch-v3-classroom' or jsonb_typeof(p) is distinct from 'object' or (select count(*) from jsonb_object_keys(p))<>3 or not(p ?& array['batch_id','members','captured_at']) or jsonb_typeof(p->'members') is distinct from 'array' then raise exception 'invalid manifest';end if;
 bid:=(p->>'batch_id')::uuid;
 if bid is null or (p->>'captured_at')::timestamptz is null or (p->>'captured_at')::timestamptz>clock_timestamp()+interval '15 seconds' then raise exception 'invalid batch identity/time';end if;
 expected_count:=jsonb_array_length(p->'members');if expected_count not between 1 and 50 then raise exception 'invalid batch size';end if;
 select source_id into strict sid from loxada_dw.source_registry where namespace=p_peer and enabled and environment='classroom';
 hash:=encode(sha256(convert_to(p::text,'UTF8')),'hex');
 insert into loxada_dw.source_batch(source_id,batch_id,manifest,fingerprint) values(sid,bid,p,hash) on conflict do nothing;
 select * into strict batch from loxada_dw.source_batch where source_id=sid and batch_id=bid for update;
 if batch.manifest is distinct from p then raise exception 'manifest replay conflict';end if;
 if batch.reconciled_at is not null then return jsonb_build_object('status','accepted','batch_id',bid,'fingerprint',hash,'count',expected_count);end if;
 for member in select value from jsonb_array_elements(p->'members') loop
  if jsonb_typeof(member) is distinct from 'object' or (select count(*) from jsonb_object_keys(member))<>3 or not(member ?& array['event_id','event_type','payload_hash']) or coalesce(member->>'payload_hash','') !~ '^[a-f0-9]{64}$' or coalesce(member->>'event_type','') not in ('order.line.accepted','sale.line.fulfilled','money.verified','stock.movement.recorded','supplier.payable.recognized','supplier.settlement.confirmed') then raise exception 'invalid member';end if;
  insert into loxada_dw.source_batch_member(source_id,batch_id,event_id,event_type,payload_hash) values(sid,bid,(member->>'event_id')::uuid,member->>'event_type',member->>'payload_hash') on conflict(source_id,batch_id,event_id) do nothing;
 end loop;
 if (select count(*) from loxada_dw.source_batch_member where source_id=sid and batch_id=bid)<>expected_count then raise exception 'duplicate member';end if;
 select count(*) filter(where i.id is null or i.applied_at is null),count(*) filter(where i.id is not null and (i.event_type<>m.event_type or encode(sha256(convert_to((i.envelope->'payload')::text,'UTF8')),'hex')<>m.payload_hash)) into missing_count,conflicts
 from loxada_dw.source_batch_member m left join loxada_dw.inbox i on i.source_id=m.source_id and i.event_id=m.event_id::text where m.source_id=sid and m.batch_id=bid;
 if conflicts>0 then return jsonb_build_object('status','rejected','batch_id',bid,'fingerprint',hash,'count',expected_count);end if;
 if missing_count>0 then return jsonb_build_object('status','staged','batch_id',bid,'fingerprint',hash,'count',expected_count,'missing',missing_count);end if;
 update loxada_dw.source_batch set reconciled_at=clock_timestamp() where source_id=sid and batch_id=bid;
 return jsonb_build_object('status','accepted','batch_id',bid,'fingerprint',hash,'count',expected_count);
end$$;
revoke all on function loxada_link.receive_merch_manifest(text,jsonb) from public,anon,authenticated,service_role;
create or replace function loxada_link.dispatch(p_peer text,p_operation text,p_payload jsonb) returns jsonb language plpgsql set search_path=pg_catalog as $$
begin
 if p_operation='ping' and p_payload='{}'::jsonb then return jsonb_build_object('status','accepted','peer',loxada_link.identity());end if;
 if p_peer='merch-v3-classroom' then
 case p_operation
 when 'warehouse.event' then return loxada_link.receive_event(p_peer,p_payload);
 when 'authority.intent' then return loxada_link.receive_intent(p_peer,p_payload);
 when 'authority.terminal' then return loxada_link.receive_terminal(p_peer,p_payload);
 when 'analytics.query' then return loxada_link.receive_merch_analytics(p_peer,p_payload);
 when 'warehouse.manifest' then return loxada_link.receive_merch_manifest(p_peer,p_payload);
 else null;end case;
 end if;raise exception 'operation unavailable' using errcode='22023';
end$$;
update loxada_link.peer_key set capabilities=array_append(capabilities,'warehouse.manifest') where peer='merch-v3-classroom' and direction='receive' and enabled and not ('warehouse.manifest'=any(capabilities));;
