-- No-grant proof is durable and serialized with grant creation, including cancel-before-arrival.
create table loxada_hq.anime_no_grant(
 source_intent uuid primary key,evidence_hash text not null check(evidence_hash~'^[0-9a-f]{64}$'),decision_id uuid not null unique default gen_random_uuid(),
 reason text not null check(reason in ('cancelled','declined')),decided_by uuid references loxada_hq.account(id),findings text,decided_at timestamptz not null default clock_timestamp(),
 check((reason='declined')=(decided_by is not null))
);
alter table loxada_hq.anime_no_grant enable row level security;
revoke all on loxada_hq.anime_no_grant from public,anon,authenticated;
create function loxada_link.anime_no_grant_payload(n loxada_hq.anime_no_grant) returns jsonb language sql stable set search_path=pg_catalog as $$
 select jsonb_build_object('intent_id',n.source_intent,'evidence_hash',n.evidence_hash,'decision_id',n.decision_id,'reason',n.reason)
$$;
create function loxada_link.receive_anime_cancel(p jsonb) returns jsonb language plpgsql set search_path=pg_catalog as $$
declare k uuid;h text;i loxada_hq.anime_acquisition_intent%rowtype;n loxada_hq.anime_no_grant%rowtype;g uuid;
begin
 if jsonb_typeof(p) is distinct from 'object' or not(p ?& array['intent_id','evidence_hash']) or p-array['intent_id','evidence_hash']<>'{}'::jsonb or coalesce(p->>'evidence_hash','')!~'^[0-9a-f]{64}$' then raise exception 'Invalid cancellation';end if;
 k:=(p->>'intent_id')::uuid;h:=p->>'evidence_hash';if k is null then raise exception 'Missing intent';end if;
 perform pg_advisory_xact_lock(hashtextextended('anime-authority:'||k::text,0));
 select * into i from loxada_hq.anime_acquisition_intent where source_intent=k;
 if found then
 if i.evidence_hash<>h then raise exception 'Cancellation fingerprint mismatch';end if;
 select id into g from loxada_hq.anime_authority_hold where intent_id=i.id;
 if found then return jsonb_build_object('status','accepted','intent_id',k,'evidence_hash',h,'outcome','grant_exists','hold_id',g);end if;
 end if;
 insert into loxada_hq.anime_no_grant(source_intent,evidence_hash,reason) values(k,h,'cancelled') on conflict(source_intent) do nothing;
 select * into strict n from loxada_hq.anime_no_grant where source_intent=k;
 if n.evidence_hash<>h then raise exception 'No-grant fingerprint mismatch';end if;
 return jsonb_build_object('status','accepted','outcome','no_grant','decision',loxada_link.anime_no_grant_payload(n));
end $$;
create function public.hq_anime_decline(p_intent uuid,p_hash text,p_findings text) returns uuid language plpgsql security definer set search_path=pg_catalog as $$
declare a uuid;i loxada_hq.anime_acquisition_intent%rowtype;n loxada_hq.anime_no_grant%rowtype;
begin
 a:=loxada_hq.executive_actor();select * into strict i from loxada_hq.anime_acquisition_intent where id=p_intent;
 perform pg_advisory_xact_lock(hashtextextended('anime-authority:'||i.source_intent::text,0));
 if i.evidence_hash is distinct from p_hash or length(coalesce(btrim(p_findings),'')) not between 1 and 4000 then raise exception 'Exact scope and actual reason required';end if;
 if exists(select 1 from loxada_hq.anime_authority_hold where intent_id=i.id) then raise exception 'Grant exists; terminal reconciliation required';end if;
 insert into loxada_hq.anime_no_grant(source_intent,evidence_hash,reason,decided_by,findings) values(i.source_intent,i.evidence_hash,'declined',a,btrim(p_findings)) on conflict(source_intent) do nothing;
 select * into strict n from loxada_hq.anime_no_grant where source_intent=i.source_intent;
 if (n.reason,n.decided_by,n.findings) is distinct from ('declined'::text,a,btrim(p_findings)) then raise exception 'Conflicting decision';end if;
 perform loxada_link.enqueue('anime-v3-classroom','anime.authority.no_grant',n.decision_id::text,loxada_link.anime_no_grant_payload(n));
 return n.decision_id;
end $$;
CREATE OR REPLACE FUNCTION loxada_link.receive_anime_intent(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare i loxada_hq.anime_acquisition_intent%rowtype;source uuid;sup uuid;rid uuid;expiry timestamptz;total numeric:=0;amt numeric;adv numeric;line jsonb;idx integer:=0;s jsonb;
begin
 if jsonb_typeof(p) is distinct from 'object' or (select count(*) from jsonb_object_keys(p))<>11 or not(p ?& array['intent_id','version','supplier_id','supplier_role','amount_minor','currency','evidence_hash','quote_valid_until','method','lines','payment_schedule']) then raise exception 'Invalid Anime intent shape' using errcode='22023';end if;
 if p->'version' is distinct from '1'::jsonb or coalesce(p->>'supplier_role','') not in ('licensor','production_contractor') or coalesce(p->>'method','') not in ('fixed_fee','per_accepted_episode') or p->>'currency' is distinct from 'PHP' or coalesce(p->>'evidence_hash','')!~'^[0-9a-f]{64}$' or jsonb_typeof(p->'amount_minor') is distinct from 'string' or coalesce(p->>'amount_minor','')!~'^[1-9][0-9]{0,17}$' then raise exception 'Invalid Anime scope' using errcode='22023';end if;
 source:=(p->>'intent_id')::uuid;sup:=(p->>'supplier_id')::uuid;expiry:=(p->>'quote_valid_until')::timestamptz;
 if source is null or sup is null or expiry is null or jsonb_typeof(p->'lines') is distinct from 'array' or jsonb_array_length(p->'lines') not between 1 and 200 then raise exception 'Invalid Anime lines' using errcode='22023';end if;
 s:=p->'payment_schedule';
 if jsonb_typeof(s) is distinct from 'object' or s-array['trigger','advance_by_line']<>'{}'::jsonb or not(s ?& array['trigger','advance_by_line']) or coalesce(s->>'trigger','') not in ('each_accepted','all_accepted') or jsonb_typeof(s->'advance_by_line') is distinct from 'array' or jsonb_array_length(s->'advance_by_line')<>jsonb_array_length(p->'lines') then raise exception 'Structured accepted payment schedule required' using errcode='22023';end if;
 for line in select value from jsonb_array_elements(p->'lines') loop
 if jsonb_typeof(line) is distinct from 'object' or (select count(*) from jsonb_object_keys(line))<>9 or not(line ?& array['work','season','episode','version','amount_minor','territory','rights_from','rights_until','delivery_due']) or line->>'territory' is distinct from 'PH' or coalesce(line->>'amount_minor','')!~'^[1-9][0-9]{0,17}$' or jsonb_typeof(line->'amount_minor') is distinct from 'string' or exists(select 1 from unnest(array['work','season','episode','version','rights_from','rights_until','delivery_due']) k where jsonb_typeof(line->k) is distinct from 'string' or length(btrim(line->>k)) not between 1 and 500) or (line->>'rights_until')::date<=(line->>'rights_from')::date then raise exception 'Invalid exact episode scope' using errcode='22023';end if;
 perform (line->>'delivery_due')::date;
 amt:=(line->>'amount_minor')::numeric;
 if jsonb_typeof(s->'advance_by_line'->idx) is distinct from 'string' or coalesce(s->'advance_by_line'->>idx,'')!~'^[0-9]{1,18}$' then raise exception 'Invalid advance allocation';end if;
 adv:=(s->'advance_by_line'->>idx)::numeric;if adv>amt then raise exception 'Advance exceeds episode amount';end if;
 total:=total+amt;idx:=idx+1;
 end loop;
 if total<>(p->>'amount_minor')::numeric or exists(select 1 from jsonb_array_elements(p->'lines') x group by lower(btrim(x->>'work')),lower(btrim(x->>'season')),lower(btrim(x->>'episode')),lower(btrim(x->>'version')) having count(*)>1) then raise exception 'Anime total or duplicate line mismatch';end if;
 perform pg_advisory_xact_lock(hashtextextended('anime-authority:'||source::text,0));
 if exists(select 1 from loxada_hq.anime_no_grant where source_intent=source and evidence_hash<>p->>'evidence_hash') then raise exception 'No-grant fingerprint mismatch';end if;
 insert into loxada_hq.anime_acquisition_intent(source_intent,version,supplier_id,supplier_role,amount_minor,currency,evidence_hash,quote_valid_until,payload) values(source,1,sup,p->>'supplier_role',total::bigint,'PHP',p->>'evidence_hash',expiry,p) on conflict(source_intent) do nothing returning id into rid;
 if rid is null then select * into strict i from loxada_hq.anime_acquisition_intent where source_intent=source;if i.payload is distinct from p then raise exception 'Anime intent fingerprint conflict';end if;rid:=i.id;end if;
 return jsonb_build_object('status','accepted','intent_id',source,'hq_intent_id',rid);
end $function$
;
CREATE OR REPLACE FUNCTION public.hq_anime_authority_command(p_action text, p_data jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
declare actor uuid;k uuid;b loxada_hq.budget%rowtype;i loxada_hq.anime_acquisition_intent%rowtype;h loxada_hq.anime_authority_hold%rowtype;result uuid;label_value text;amt bigint;v_from timestamptz;v_to timestamptz;expiry timestamptz;occupied numeric;
begin
 actor:=loxada_hq.executive_actor();k:=(p_data->>'key')::uuid;if k is null or jsonb_typeof(p_data) is distinct from 'object' then raise exception 'Invalid operation';end if;
 if p_action='create_budget' then
 label_value:=btrim(p_data->>'label');amt:=(p_data->>'amount_minor')::bigint;v_from:=(p_data->>'valid_from')::timestamptz;v_to:=(p_data->>'valid_to')::timestamptz;
 if length(coalesce(label_value,'')) not between 1 and 150 or amt is null or amt<=0 or v_from is null or v_to is null or v_to<=v_from or v_to<=clock_timestamp() then raise exception 'Invalid budget';end if;
 insert into loxada_hq.budget(id,department,label,currency,limit_minor,approved_by,valid_from,valid_to) values(k,'anime',label_value,'PHP',amt,actor,v_from,v_to) on conflict(id) do nothing returning id into result;
 if result is null then select * into strict b from loxada_hq.budget where id=k;if (b.department,b.label,b.limit_minor,b.approved_by,b.valid_from,b.valid_to) is distinct from ('anime'::text,label_value,amt,actor,v_from,v_to) then raise exception 'Budget key conflict';end if;result:=b.id;end if;return result;
 elsif p_action='authorize_intent' then
 select * into strict b from loxada_hq.budget where id=(p_data->>'budget_id')::uuid for update;
 select * into strict i from loxada_hq.anime_acquisition_intent where id=(p_data->>'id')::uuid;
 perform pg_advisory_xact_lock(hashtextextended('anime-authority:'||i.source_intent::text,0));
 if exists(select 1 from loxada_hq.anime_no_grant where source_intent=i.source_intent) then raise exception 'Intent closed without grant';end if;
 select * into strict i from loxada_hq.anime_acquisition_intent where id=i.id for update;
 expiry:=(p_data->>'expires_at')::timestamptz;
 if i.evidence_hash is distinct from p_data->>'evidence_hash' or i.version is distinct from (p_data->>'version')::integer then raise exception 'Request changed';end if;
 select * into h from loxada_hq.anime_authority_hold where operation_key=k;
 if found then if (h.intent_id,h.budget_id,h.approved_by,h.expires_at) is distinct from (i.id,b.id,actor,expiry) then raise exception 'Authorization key conflict';end if;return h.id;end if;
 if b.department<>'anime' or b.currency<>i.currency or b.valid_from>clock_timestamp() or b.valid_to<=clock_timestamp() or expiry is null or expiry<=clock_timestamp() or expiry>least(b.valid_to,i.quote_valid_until) then raise exception 'Authorization scope or time invalid';end if;
 if exists(select 1 from loxada_hq.anime_authority_hold where intent_id=i.id) then raise exception 'Intent already authorized';end if;
 select reserved_minor+bound_minor into strict occupied from loxada_hq.budget_exposure where id=b.id;
 if occupied+i.amount_minor>b.limit_minor then raise exception 'Insufficient budget';end if;
 insert into loxada_hq.anime_authority_hold(intent_id,budget_id,approved_by,operation_key,amount_minor,expires_at) values(i.id,b.id,actor,k,i.amount_minor,expiry) returning id into result;
 perform loxada_link.enqueue('anime-v3-classroom','anime.authority.grant',result::text,jsonb_build_object('hold_id',result,'intent_id',i.source_intent,'version',i.version,'amount_minor',i.amount_minor::text,'currency',i.currency,'evidence_hash',i.evidence_hash,'expires_at',expiry));
 return result;
 else raise exception 'Invalid action';end if;
end $function$
;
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
 when 'authority.termination_request' then return loxada_link.receive_merch_termination(p_peer,p_payload);
 when 'authority.intent' then return loxada_link.receive_intent(p_peer,p_payload);
 when 'authority.terminal' then return loxada_link.receive_terminal(p_peer,p_payload);
 when 'analytics.query' then return loxada_link.receive_merch_analytics(p_peer,p_payload);
 when 'warehouse.manifest' then return loxada_link.receive_merch_manifest(p_peer,p_payload);
 when 'refund.routine_used' then return loxada_link.receive_routine_cancel_usage(p_peer,p_payload);
 when 'refund.request' then return loxada_link.receive_refund_request(p_peer,p_payload);
 when 'refund.terminal' then return loxada_link.receive_refund_terminal(p_peer,p_payload);
 when 'warehouse.period' then return loxada_link.receive_period_revision(p_peer,p_payload);
 else null;end case;
 end if;
 if p_peer='anime-v3-classroom' then
 case p_operation when 'anime.authority.cancel' then return loxada_link.receive_anime_cancel(p_payload);when 'anime.authority.intent' then return loxada_link.receive_anime_intent(p_payload);when 'anime.authority.terminal' then return loxada_link.receive_anime_terminal(p_payload);else null;end case;
 end if;raise exception 'operation unavailable' using errcode='22023';
end$function$
;
CREATE OR REPLACE FUNCTION loxada_link.on_result(p_job loxada_link.job, p_result jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
begin
 if p_job.operation='authority.termination_decision' and p_result->>'status'='accepted' then
  perform loxada_hq.record_merch_termination_outcome(p_job.payload,p_result);
 end if;
 if p_job.operation='ping' and p_result->>'status'='accepted' and p_result->>'peer' is distinct from p_job.peer then raise exception 'peer response mismatch';end if;
 if p_job.peer='anime-v3-classroom' and p_job.operation='anime.authority.no_grant' and p_result->>'status'='accepted' and (p_result->>'decision_id',p_result->>'intent_id') is distinct from (p_job.payload->>'decision_id',p_job.payload->>'intent_id') then raise exception 'No-grant receipt mismatch';end if;
 if p_job.peer='anime-v3-classroom' and p_job.operation='anime.authority.grant' and p_result->>'status'='accepted' and p_result->>'hold_id' is distinct from p_job.payload->>'hold_id' then raise exception 'Anime grant receipt mismatch';end if;
 if p_job.operation='authority.grant' and p_result->>'status'='accepted' and p_result->>'hold_id' is distinct from p_job.payload->>'hold_id' then raise exception 'grant response mismatch';end if;
 if p_job.operation='customer.terms' and p_result->>'status'='accepted' then
 if (p_result->>'terms_id',p_result->>'revision',p_result->>'terms_hash') is distinct from (p_job.payload->>'terms_id',p_job.payload->>'revision',p_job.payload->>'terms_hash') then raise exception 'terms acknowledgement mismatch';end if;
 update loxada_hq.customer_terms set acknowledged_at=coalesce(acknowledged_at,clock_timestamp()) where id=(p_job.payload->>'terms_id')::uuid and terms_hash=p_result->>'terms_hash';
 if not found then raise exception 'terms publication missing';end if;
 end if;
 if p_job.operation='refund.routine_policy' and p_result->>'status'='accepted' then
 if (p_result->>'policy_id',p_result->>'approval_hash') is distinct from (p_job.payload->>'policy_id',p_job.payload->>'approval_hash') then raise exception 'routine policy acknowledgement mismatch';end if;
 update loxada_hq.routine_cancel_policy set acknowledged_at=coalesce(acknowledged_at,clock_timestamp()) where id=(p_job.payload->>'policy_id')::uuid and approval_hash=p_result->>'approval_hash';
 if not found then raise exception 'routine policy missing';end if;
 end if;
 if p_job.operation='refund.revoke_routine_policy' and p_result->>'status'='accepted' then
 if (p_result->>'policy_id',(p_result->>'revoked_at')::timestamptz,p_result->>'reason_hash') is distinct from (p_job.payload->>'policy_id',(p_job.payload->>'revoked_at')::timestamptz,p_job.payload->>'reason_hash') then raise exception 'routine revocation acknowledgement mismatch';end if;
 update loxada_hq.routine_cancel_policy set revocation_ack_at=coalesce(revocation_ack_at,clock_timestamp()) where id=(p_job.payload->>'policy_id')::uuid and revoked_at=(p_result->>'revoked_at')::timestamptz;
 if not found then raise exception 'routine policy missing';end if;
 end if;
 if p_job.operation='refund.grant' and p_result->>'status'='accepted' and p_result->>'authority_id' is distinct from p_job.payload->>'authority_id' then raise exception 'refund grant response mismatch';end if;
 if p_job.operation='refund.delegation' and p_result->>'status'='accepted' and p_result->>'delegation_id' is distinct from p_job.payload->>'delegation_id' then raise exception 'delegation response mismatch';end if;
 if p_job.operation='refund.revoke_delegation' and p_result->>'status'='accepted' then
 if (p_result->>'delegation_id', (p_result->>'revoked_at')::timestamptz,p_result->>'reason_hash') is distinct from (p_job.payload->>'delegation_id',(p_job.payload->>'revoked_at')::timestamptz,p_job.payload->>'reason_hash') then raise exception 'revocation receipt mismatch';end if;
 update loxada_hq.finance_review_delegation set revocation_ack_at=coalesce(revocation_ack_at,clock_timestamp()) where id=(p_job.payload->>'delegation_id')::uuid and revoked_at=(p_job.payload->>'revoked_at')::timestamptz;
 if not found then raise exception 'revocation receipt missing source';end if;
 end if;
end $function$
;
CREATE OR REPLACE FUNCTION public.hq_anime_authority_workspace()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
begin perform loxada_hq.executive_actor();
 return jsonb_build_object('budgets',coalesce((select jsonb_agg(to_jsonb(x) order by x.valid_from desc) from (select b.id,b.label,b.limit_minor,b.valid_from,b.valid_to,e.reserved_minor,e.bound_minor,e.available_minor from loxada_hq.budget b join loxada_hq.budget_exposure e on e.id=b.id where b.department='anime' order by b.valid_from desc limit 100)x),'[]'::jsonb),
 'requests',coalesce((select jsonb_agg(to_jsonb(x) order by x.received_at desc) from (select i.id,i.source_intent,i.version,i.supplier_role,i.amount_minor,i.evidence_hash,i.quote_valid_until,i.payload,i.received_at,h.id hold_id,h.state,h.expires_at,h.terminal,n.reason no_grant_reason from loxada_hq.anime_acquisition_intent i left join loxada_hq.anime_authority_hold h on h.intent_id=i.id left join loxada_hq.anime_no_grant n on n.source_intent=i.source_intent order by i.received_at desc limit 100)x),'[]'::jsonb));
end $function$
;
revoke all on function loxada_link.anime_no_grant_payload(loxada_hq.anime_no_grant),loxada_link.receive_anime_cancel(jsonb),public.hq_anime_decline(uuid,text,text) from public,anon,authenticated;
grant execute on function public.hq_anime_decline(uuid,text,text) to authenticated;
