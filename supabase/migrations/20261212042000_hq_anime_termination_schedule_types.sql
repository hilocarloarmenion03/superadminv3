-- Correct Anime termination preflight to accept the source's canonical string-encoded advance amounts.
create or replace function loxada_link.receive_anime_termination_request(p_peer text,p jsonb) returns jsonb
language plpgsql set search_path=pg_catalog as $$
declare k uuid;h loxada_hq.anime_authority_hold%rowtype;i loxada_hq.anime_acquisition_intent%rowtype;
 r loxada_hq.anime_termination_request;v jsonb;line record;n integer;line_count integer;
 accepted_sum numeric;remaining_sum numeric;original_sum numeric;request_hash text;
begin
 if p_peer<>'anime-v3-classroom' or jsonb_typeof(p) is distinct from 'object'
  or (select count(*) from jsonb_object_keys(p))<>4
  or not(p ?& array['termination_id','evidence_hash','accepted_by','evidence']) then
  raise exception 'invalid Anime termination request';end if;
 k:=(p->>'termination_id')::uuid;v:=p->'evidence';
 if k is null or (p->>'accepted_by')::uuid is null or jsonb_typeof(v) is distinct from 'object'
  or (select count(*) from jsonb_object_keys(v))<>13
  or not(v ?& array['commitment_id','hold_id','original_hash','supplier_id','original_minor','surviving_minor','release_minor','currency','accepted','remaining','delivery_history','reason','proposer'])
  or p->>'evidence_hash' is distinct from encode(sha256(convert_to(v::text,'UTF8')),'hex')
  or coalesce(length(btrim(v->>'reason')),0) not between 1 and 4000
  or v->>'proposer' is null or (v->>'proposer')::uuid is not distinct from (p->>'accepted_by')::uuid
  or v->>'currency' is distinct from 'PHP'
  or jsonb_typeof(v->'accepted') is distinct from 'array'
  or jsonb_typeof(v->'remaining') is distinct from 'array'
  or jsonb_typeof(v->'delivery_history') is distinct from 'array'
  or coalesce(v->>'original_minor','')!~'^[1-9][0-9]{0,17}$'
  or coalesce(v->>'surviving_minor','')!~'^[0-9]{1,18}$'
  or coalesce(v->>'release_minor','')!~'^[1-9][0-9]{0,17}$' then
  raise exception 'invalid Anime termination evidence';end if;
 select * into strict h from loxada_hq.anime_authority_hold where id=(v->>'hold_id')::uuid for update;
 select * into strict i from loxada_hq.anime_acquisition_intent where id=h.intent_id;
 if h.state<>'bound' or h.terminal->>'disposition'<>'bound'
  or h.terminal->>'commitment_id' is distinct from v->>'commitment_id'
  or i.evidence_hash is distinct from v->>'original_hash'
  or i.supplier_id::text is distinct from v->>'supplier_id'
  or h.amount_minor::text is distinct from v->>'original_minor'
  or i.currency is distinct from v->>'currency'
  or i.payload->>'method' is distinct from 'per_accepted_episode'
  or i.payload#>>'{payment_schedule,trigger}' is distinct from 'each_accepted'
  or exists(select 1 from jsonb_array_elements(i.payload#>'{payment_schedule,advance_by_line}') x where (x#>>'{}')::numeric<>0) then
  raise exception 'Anime termination outside eligible original commitment';end if;
 line_count:=jsonb_array_length(i.payload->'lines');
 if jsonb_array_length(v->'accepted')+jsonb_array_length(v->'remaining')<>line_count then
  raise exception 'Anime termination lines are not a complete partition';end if;
 if exists(select 1 from jsonb_array_elements(v->'accepted') x
    where jsonb_typeof(x) is distinct from 'object' or (select count(*) from jsonb_object_keys(x))<>4
     or not(x ?& array['line_no','amount_minor','delivery_id','inspection_id'])
     or coalesce(x->>'line_no','')!~'^[1-9][0-9]*$'
     or coalesce(x->>'amount_minor','')!~'^[1-9][0-9]*$'
     or (x->>'delivery_id')::uuid is null or (x->>'inspection_id')::uuid is null)
  or exists(select 1 from jsonb_array_elements(v->'remaining') x
    where jsonb_typeof(x) is distinct from 'object' or (select count(*) from jsonb_object_keys(x))<>2
     or not(x ?& array['line_no','amount_minor'])
     or coalesce(x->>'line_no','')!~'^[1-9][0-9]*$'
     or coalesce(x->>'amount_minor','')!~'^[1-9][0-9]*$') then
  raise exception 'Anime termination line evidence invalid';end if;
 if (select count(distinct line_no) from (
   select (x->>'line_no')::integer line_no from jsonb_array_elements(v->'accepted') x
   union all select (x->>'line_no')::integer from jsonb_array_elements(v->'remaining') x
 ) q)<>line_count then raise exception 'Anime termination duplicate line';end if;
 for line in select value,ordinality from jsonb_array_elements(i.payload->'lines') with ordinality loop
  select count(*) into n from (
   select 1 from jsonb_array_elements(v->'accepted') x where (x->>'line_no')::integer=line.ordinality
    and (x->>'amount_minor')::bigint=(line.value->>'amount_minor')::bigint
   union all
   select 1 from jsonb_array_elements(v->'remaining') x where (x->>'line_no')::integer=line.ordinality
    and (x->>'amount_minor')::bigint=(line.value->>'amount_minor')::bigint
  ) q;
  if n<>1 then raise exception 'Anime termination line differs from original scope';end if;
 end loop;
 select coalesce(sum((x->>'amount_minor')::numeric),0) into accepted_sum from jsonb_array_elements(v->'accepted') x;
 select coalesce(sum((x->>'amount_minor')::numeric),0) into remaining_sum from jsonb_array_elements(v->'remaining') x;
 original_sum:=h.amount_minor;
 if accepted_sum<>(v->>'surviving_minor')::numeric or remaining_sum<>(v->>'release_minor')::numeric
  or accepted_sum+remaining_sum<>original_sum then raise exception 'Anime termination amount conservation failed';end if;
 request_hash:=encode(sha256(convert_to(p::text,'UTF8')),'hex');
 select * into r from loxada_hq.anime_termination_request where id=k for update;
 if found then if r.request_payload is distinct from p then raise exception 'Anime termination request conflict';end if;
  return jsonb_build_object('status','accepted','termination_id',k,'request_hash',r.request_hash);end if;
 if exists(select 1 from loxada_hq.anime_termination_request where hold_id=h.id and (outcome is null or outcome='effective')) then
  raise exception 'Anime termination already outstanding or effective';end if;
 insert into loxada_hq.anime_termination_request(id,hold_id,request_payload,request_hash)
 values(k,h.id,p,request_hash);
 return jsonb_build_object('status','accepted','termination_id',k,'request_hash',request_hash);
end $$;

