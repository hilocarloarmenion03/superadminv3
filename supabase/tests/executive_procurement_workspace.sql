begin;
do $$
declare a record;t record;rid uuid:=gen_random_uuid();sku uuid:=gen_random_uuid();bid uuid:=gen_random_uuid();iid uuid;hold uuid;key uuid:=gen_random_uuid();hash text:=repeat('a',64);failed boolean:=false;w jsonb;
begin
 select ac.id,ac.auth_id,ss.id sid into strict a from loxada_hq.account ac join lateral (select id from auth.sessions where user_id=ac.auth_id and created_at>=ac.session_valid_after and (not_after is null or not_after>now()) order by created_at desc limit 1) ss on true where ac.role='executive';
 select ac.id,ac.auth_id,ss.id sid into strict t from loxada_hq.account ac join lateral (select id from auth.sessions where user_id=ac.auth_id and created_at>=ac.session_valid_after and (not_after is null or not_after>now()) order by created_at desc limit 1) ss on true where ac.role='technical_administrator';
 perform set_config('request.jwt.claims',jsonb_build_object('sub',t.auth_id,'session_id',t.sid,'role','authenticated')::text,true);
 begin perform public.hq_procurement_workspace();exception when insufficient_privilege then failed:=true;end;
 if not failed then raise exception 'technical role commercial scope';end if;
 perform set_config('request.jwt.claims',jsonb_build_object('sub',a.auth_id,'session_id',a.sid,'role','authenticated')::text,true);
 perform public.hq_procurement_command('create_budget',jsonb_build_object('key',bid,'label','Rollback-only budget fixture','amount_minor',100000,'valid_from',clock_timestamp()-interval '1 day','valid_to',clock_timestamp()+interval '30 days'));
 insert into loxada_hq.procurement_intent(source_namespace,source_intent_id,source_version,supplier_key,sku_key,quantity,unit_cost_minor,currency,evidence_hash) values('merch-v3-classroom',rid,1,gen_random_uuid(),sku,5,10000,'PHP',hash) returning id into iid;
 hold:=public.hq_procurement_command('authorize_intent',jsonb_build_object('key',key,'id',iid,'budget_id',bid,'evidence_hash',hash,'version',1,'expires_at',now()+interval '1 day'));
 if public.hq_procurement_command('authorize_intent',jsonb_build_object('key',key,'id',iid,'budget_id',bid,'evidence_hash',hash,'version',1,'expires_at',now()+interval '1 day'))<>hold then raise exception 'grant replay';end if;
 if not exists(select 1 from loxada_hq.budget_exposure where id=bid and reserved_minor=50000 and available_minor=50000) then raise exception 'exposure';end if;
 if not exists(select 1 from loxada_link.job where operation='authority.grant' and payload->>'hold_id'=hold::text) then raise exception 'grant not queued';end if;
 w:=public.hq_procurement_workspace();
 if jsonb_typeof(w->'termination_requests') is distinct from 'array' or jsonb_typeof(w->'standing_policies') is distinct from 'array' or jsonb_typeof(w->'budgets') is distinct from 'array' or jsonb_typeof(w->'requests') is distinct from 'array' then raise exception 'workspace collection projection';end if;
 if not exists(select 1 from jsonb_array_elements(w->'requests') x where x->>'id'=iid::text and x->>'state'='reserved') then raise exception 'grant not visible';end if;
end$$;
select 'passed: Executive-only workspace, budget, exact hold replay and grant queue' result;
rollback;