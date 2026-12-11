-- P06/P10: deliver exact approved contractual credit scope in the signed grant.
CREATE OR REPLACE FUNCTION loxada_link.queue_grant(p_hold uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare h loxada_hq.authority_hold%rowtype;i loxada_hq.procurement_intent%rowtype;
begin
 select * into strict h from loxada_hq.authority_hold where id=p_hold for share;
 select * into strict i from loxada_hq.procurement_intent where id=h.intent_id;
 if h.state<>'reserved' or h.amount_minor<>i.amount_minor or i.source_namespace<>'merch-v3-classroom' then raise exception 'grant unavailable';end if;
 return loxada_link.enqueue(i.source_namespace,'authority.grant',h.id::text,jsonb_build_object('hold_id',h.id,'intent_id',i.source_intent_id,'version',i.source_version,'supplier_id',i.supplier_key,'sku_id',i.sku_key,'quantity',i.quantity::text,'unit_cost_minor',i.unit_cost_minor::text,'amount_minor',h.amount_minor::text,'currency',i.currency,'evidence_hash',i.evidence_hash,'granted_at',h.granted_at,'expires_at',h.expires_at)||case when i.fixed_fee_minor is not null then jsonb_build_object('fixed_fee_minor',i.fixed_fee_minor::text) else '{}'::jsonb end||case when i.credit_limit_minor>0 then jsonb_build_object('credit_limit_minor',i.credit_limit_minor::text,'credit_terms_hash',i.credit_terms_hash) else '{}'::jsonb end);
end $function$;