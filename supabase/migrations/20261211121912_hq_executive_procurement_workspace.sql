-- FR-HQ03 / IX03: Executive-only budget and exact procurement authorization.
create function loxada_hq.executive_actor() returns uuid language plpgsql security definer set search_path=pg_catalog as $$
declare actor uuid;
begin
 select id into actor from loxada_hq.account where auth_id=loxada_enrollment.subject() and active and role='executive' for update;
 if actor is null then raise exception 'executive authority required' using errcode='42501';end if;
 return actor;
end$$;
revoke all on function loxada_hq.executive_actor() from public,anon,authenticated,service_role;
create function public.hq_procurement_workspace() returns jsonb language plpgsql security definer set search_path=pg_catalog as $$
declare actor uuid;
begin
 actor:=loxada_hq.executive_actor();
 return jsonb_build_object(
 'budgets',coalesce((select jsonb_agg(to_jsonb(x) order by x.valid_from desc,x.id) from (select b.id,b.label,b.limit_minor,b.valid_from,b.valid_to,e.reserved_minor,e.bound_minor,e.available_minor from loxada_hq.budget b join loxada_hq.budget_exposure e on e.id=b.id where b.department='merchandise' order by b.valid_from desc limit 100) x),'[]'),
 'requests',coalesce((select jsonb_agg(to_jsonb(x) order by x.created_at desc,x.id) from (select i.id,i.source_intent_id,i.source_version,i.supplier_key,i.sku_key,i.quantity,i.unit_cost_minor,i.amount_minor,i.currency,i.evidence_hash,i.created_at,h.id hold_id,h.state,h.expires_at,t.disposition,t.received_at from loxada_hq.procurement_intent i left join loxada_hq.authority_hold h on h.intent_id=i.id left join loxada_hq.terminal_receipt t on t.hold_id=h.id where i.source_namespace='merch-v3-classroom' order by i.created_at desc limit 100) x),'[]'));
end$$;
create function public.hq_procurement_command(p_action text,p_data jsonb) returns uuid language plpgsql security definer set search_path=pg_catalog as $$
declare actor uuid;k uuid;v_from timestamptz;v_to timestamptz;amt bigint;label_value text;result uuid;b loxada_hq.budget;
begin
 actor:=loxada_hq.executive_actor();
 if jsonb_typeof(p_data) is distinct from 'object' or length(p_data::text)>8000 then raise exception 'invalid input';end if;
 k:=(p_data->>'key')::uuid;
 if p_action='create_budget' then
  label_value:=trim(p_data->>'label');amt:=(p_data->>'amount_minor')::bigint;v_from:=(p_data->>'valid_from')::timestamptz;v_to:=(p_data->>'valid_to')::timestamptz;
  if coalesce(length(label_value),0) not between 1 and 150 or amt is null or amt<=0 or v_from is null or v_to is null or v_to<=v_from or v_to<=clock_timestamp() then raise exception 'invalid budget';end if;
  insert into loxada_hq.budget(id,department,label,currency,limit_minor,approved_by,valid_from,valid_to) values(k,'merchandise',label_value,'PHP',amt,actor,v_from,v_to) on conflict(id) do nothing returning id into result;
  if result is null then select * into strict b from loxada_hq.budget where id=k;if (b.department,b.label,b.limit_minor,b.approved_by,b.valid_from,b.valid_to) is distinct from ('merchandise'::text,label_value,amt,actor,v_from,v_to) then raise exception 'budget key conflict';end if;result:=b.id;end if;
  return result;
 elsif p_action='authorize_intent' then
  if not exists(select 1 from loxada_hq.procurement_intent where id=(p_data->>'id')::uuid and evidence_hash=p_data->>'evidence_hash' and source_version=(p_data->>'version')::integer) then raise exception 'request changed';end if;
  return loxada_hq.reserve_procurement(actor,(p_data->>'budget_id')::uuid,(p_data->>'id')::uuid,k::text,(p_data->>'expires_at')::timestamptz);
 else raise exception 'invalid action';end if;
end$$;
revoke all on function public.hq_procurement_workspace(),public.hq_procurement_command(text,jsonb) from public,anon,service_role;
grant execute on function public.hq_procurement_workspace(),public.hq_procurement_command(text,jsonb) to authenticated;;
