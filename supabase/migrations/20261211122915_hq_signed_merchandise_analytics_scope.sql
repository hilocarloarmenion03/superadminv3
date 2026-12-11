-- Scoped signed, read-only Merchandise analytical request. Peer identity is verified by receive().
create function loxada_link.receive_merch_analytics(p_peer text,p jsonb) returns jsonb language plpgsql set search_path=pg_catalog as $$
declare q jsonb;r jsonb;issued bigint;expires bigint;now_s bigint:=floor(extract(epoch from clock_timestamp()));
begin
 if p_peer<>'merch-v3-classroom' or jsonb_typeof(p) is distinct from 'object' or (select count(*) from jsonb_object_keys(p))<>8 or not(p ?& array['request_id','actor_id','role','department','grant_revision','issued','expires','query']) or p->>'role' is distinct from 'administrator' or p->>'department' is distinct from 'merchandise' or (p->>'actor_id')::uuid is null or (p->>'request_id')::uuid is null or (p->>'grant_revision')::timestamptz is null then raise exception 'invalid analytical scope' using errcode='42501';end if;
 issued:=(p->>'issued')::bigint;expires:=(p->>'expires')::bigint;
 if issued is null or expires is null or expires-issued<>90 or issued>now_s+15 or expires<=now_s then raise exception 'expired analytical assertion' using errcode='42501';end if;
 q:=p->'query';r:=loxada_dw.query_merchandise(q);
 if octet_length(r::text)>45000 or jsonb_array_length(r->'cells')>200 then raise exception 'narrow analytical query';end if;
 return jsonb_build_object('status','accepted','request_id',p->>'request_id','actor_id',p->>'actor_id','query_hash',encode(sha256(convert_to(q::text,'UTF8')),'hex'),'report',r);
end$$;
revoke all on function loxada_link.receive_merch_analytics(text,jsonb) from public,anon,authenticated,service_role;
create or replace function loxada_link.dispatch(p_peer text,p_operation text,p_payload jsonb) returns jsonb language plpgsql set search_path=pg_catalog as $$
begin
 if p_operation='ping' and p_payload='{}'::jsonb then return jsonb_build_object('status','accepted','peer',loxada_link.identity());end if;
 if p_peer='merch-v3-classroom' then
 case p_operation
 when 'warehouse.event' then return loxada_link.receive_event(p_peer,p_payload);
 when 'authority.intent' then return loxada_link.receive_intent(p_peer,p_payload);
 when 'authority.terminal' then return loxada_link.receive_terminal(p_peer,p_payload);
 when 'analytics.query' then return loxada_link.receive_merch_analytics(p_peer,p_payload);
 else null;end case;
 end if;raise exception 'operation unavailable' using errcode='22023';
end$$;
update loxada_link.peer_key set capabilities=array_append(capabilities,'analytics.query') where peer='merch-v3-classroom' and direction='receive' and enabled and not ('analytics.query'=any(capabilities));;
