begin;
do $$
declare eu uuid:=gen_random_uuid(); tu uuid:=gen_random_uuid(); e uuid; t uuid; b uuid; i1 uuid; i2 uuid; h1 uuid; h2 uuid; remote1 uuid:=gen_random_uuid(); remote2 uuid:=gen_random_uuid(); sup uuid:=gen_random_uuid(); sku uuid:=gen_random_uuid(); expires timestamptz:=clock_timestamp()+interval '15 minutes'; bound_time timestamptz; key1 uuid:=gen_random_uuid();
begin
 insert into auth.users(id,aud,role,email) values(eu,'authenticated','authenticated','executive-'||eu||'@example.invalid'),(tu,'authenticated','authenticated','tech-'||tu||'@example.invalid');
 insert into loxada_hq.account(auth_id,role,display_name) values(eu,'executive','Isabel Reyes') returning id into e;
 insert into loxada_hq.account(auth_id,role,display_name) values(tu,'technical_administrator','Marco Cruz') returning id into t;
 insert into loxada_hq.budget(department,label,currency,limit_minor,approved_by,valid_from,valid_to) values('merchandise','Art Print Procurement','PHP',10000,e,now()-interval '1 hour',now()+interval '1 day') returning id into b;
 insert into loxada_hq.procurement_intent(source_namespace,source_intent_id,source_version,supplier_key,sku_key,quantity,unit_cost_minor,currency,evidence_hash) values('merch-v3-classroom',remote1,1,sup,sku,2,4000,'PHP',repeat('a',64)) returning id into i1;
 insert into loxada_hq.procurement_intent(source_namespace,source_intent_id,source_version,supplier_key,sku_key,quantity,unit_cost_minor,currency,evidence_hash) values('merch-v3-classroom',remote2,1,sup,sku,1,4000,'PHP',repeat('b',64)) returning id into i2;
 begin perform loxada_hq.reserve_procurement(t,b,i1,'bad-role',expires); raise exception 'tech approval accepted' using errcode='ZX001'; exception when insufficient_privilege then null; end;
 h1:=loxada_hq.reserve_procurement(e,b,i1,'approve-1',expires);
 if loxada_hq.reserve_procurement(e,b,i1,'approve-1',expires)<>h1 then raise exception 'approval replay'; end if;
 begin perform loxada_hq.reserve_procurement(e,b,i2,'approve-2',expires); raise exception 'overspend accepted' using errcode='ZX001'; exception when sqlstate 'P0001' then if sqlerrm<>'insufficient budget' then raise; end if; end;
 -- Simulate clock elapsed by moving fixture timestamps, without changing real server clock.
 update loxada_hq.authority_hold set granted_at=now()-interval '2 hours',expires_at=now()-interval '1 hour' where id=h1;
 if (select available_minor from loxada_hq.budget_exposure where id=b)<>2000 then raise exception 'expiry freed unresolved capacity'; end if;
 begin perform loxada_hq.reserve_procurement(e,b,i2,'approve-2',expires); raise exception 'expiry overspend accepted' using errcode='ZX001'; exception when sqlstate 'P0001' then if sqlerrm<>'insufficient budget' then raise; end if; end;
 begin perform loxada_hq.reconcile_terminal(h1,'merch-v3-classroom',remote1,1,repeat('b',64),'wrong-hash','never_bound',null,now()); raise exception 'changed evidence accepted' using errcode='ZX001'; exception when sqlstate 'P0001' then if sqlerrm<>'terminal scope mismatch' then raise; end if; end;
 if loxada_hq.reconcile_terminal(h1,'merch-v3-classroom',remote1,1,repeat('a',64),'terminal-1','never_bound',null,now())<>'released' then raise exception 'release failed'; end if;
 if loxada_hq.reconcile_terminal(h1,'merch-v3-classroom',remote1,1,repeat('a',64),'terminal-1','never_bound',null,now())<>'released' then raise exception 'release replay failed'; end if;
 h2:=loxada_hq.reserve_procurement(e,b,i2,'approve-2',expires);
 bound_time:=clock_timestamp();
 if loxada_hq.reconcile_terminal(h2,'merch-v3-classroom',remote2,1,repeat('b',64),'terminal-2','bound',key1,bound_time)<>'bound' then raise exception 'bind failed'; end if;
 if loxada_hq.reconcile_terminal(h2,'merch-v3-classroom',remote2,1,repeat('b',64),'terminal-2','bound',key1,bound_time)<>'bound' then raise exception 'bind replay failed'; end if;
 if not exists(select 1 from loxada_hq.budget_exposure where id=b and reserved_minor=0 and bound_minor=4000 and available_minor=6000) then raise exception 'budget reconciliation failed'; end if;
end $$;
select jsonb_build_object('result','passed','budget_minor',limit_minor,'reserved_minor',reserved_minor,'bound_minor',bound_minor,'available_minor',available_minor) as evidence from loxada_hq.budget_exposure;
rollback;
