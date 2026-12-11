CREATE OR REPLACE FUNCTION loxada_link.receive_refund_request(p_peer text, p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare r loxada_hq.refund_request;d loxada_hq.finance_review_delegation;k uuid;amt bigint;
begin
 if p_peer<>'merch-v3-classroom' or jsonb_typeof(p) is distinct from 'object' or (select count(*) from jsonb_object_keys(p))<>15 or not(p ?& array['proposal_id','case_id','line_id','charge_id','obligation_id','amount_minor','currency','evidence_hash','proposer','reviewer','delegation_id','proposal_hash','proposal_evidence','findings','return_id']) or p->>'currency' is distinct from 'PHP' or coalesce(p->>'evidence_hash','') !~ '^[a-f0-9]{64}$' or coalesce(p->>'amount_minor','') !~ '^[1-9][0-9]{0,17}$' or (p->>'proposer')::uuid is not distinct from (p->>'reviewer')::uuid then raise exception 'invalid refund request';end if;
 if coalesce(length(trim(p->>'proposal_evidence')),0) not between 1 and 2000 or coalesce(length(trim(p->>'findings')),0) not between 1 and 2000 or p->>'proposal_hash' is distinct from encode(sha256(convert_to(jsonb_build_object('case',(p->>'case_id')::uuid,'line',(p->>'line_id')::uuid,'return',(p->>'return_id')::uuid,'charge',(p->>'charge_id')::uuid,'obligation',(p->>'obligation_id')::uuid,'amount_minor',(p->>'amount_minor')::bigint,'currency','PHP','evidence',p->>'proposal_evidence')::text,'UTF8')),'hex') or p->>'evidence_hash' is distinct from encode(sha256(convert_to(jsonb_build_object('proposal_hash',p->>'proposal_hash','reviewer',(p->>'reviewer')::uuid,'delegation',(p->>'delegation_id')::uuid,'decision','recommend','findings',p->>'findings')::text,'UTF8')),'hex') then raise exception 'evidence fingerprint mismatch';end if;
 k:=(p->>'proposal_id')::uuid;amt:=(p->>'amount_minor')::bigint;
 if (p->>'case_id')::uuid is null or (p->>'line_id')::uuid is null or (p->>'charge_id')::uuid is null or (p->>'obligation_id')::uuid is null then raise exception 'missing reference';end if;
 select * into r from loxada_hq.refund_request where id=k for update;
 if found then if r.request is distinct from p then raise exception 'refund request conflict';end if;return jsonb_build_object('status','accepted','proposal_id',k);end if;
 select * into strict d from loxada_hq.finance_review_delegation where id=(p->>'delegation_id')::uuid and staff_key=(p->>'reviewer')::uuid and revoked_at is null and valid_until>clock_timestamp() for share;
 insert into loxada_hq.refund_request(id,request,amount_minor,evidence_hash,delegation_id) values(k,p,amt,p->>'evidence_hash',d.id);
 return jsonb_build_object('status','accepted','proposal_id',k);
end$function$;
CREATE OR REPLACE FUNCTION loxada_link.on_result(p_job loxada_link.job, p_result jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
begin
 if p_job.operation='ping' and p_result->>'status'='accepted' and p_result->>'peer' is distinct from p_job.peer then raise exception 'peer response mismatch';end if;
 if p_job.operation='authority.grant' and p_result->>'status'='accepted' and p_result->>'hold_id' is distinct from p_job.payload->>'hold_id' then raise exception 'grant response mismatch';end if;
 if p_job.operation='refund.grant' and p_result->>'status'='accepted' and p_result->>'authority_id' is distinct from p_job.payload->>'authority_id' then raise exception 'refund grant response mismatch';end if;
 if p_job.operation='refund.delegation' and p_result->>'status'='accepted' and p_result->>'delegation_id' is distinct from p_job.payload->>'delegation_id' then raise exception 'delegation response mismatch';end if;
end $function$;;
