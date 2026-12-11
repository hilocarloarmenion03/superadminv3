begin;
do $$
declare r jsonb;st date:=date_trunc('week',(clock_timestamp() at time zone 'Asia/Manila')::date)::date-112;
begin
 r:=loxada_dw.query_merchandise(jsonb_build_object('analysis','prescriptive','sku',gen_random_uuid(),'start',st,'end',st+111));
 if r->>'analysis'<>'prescriptive' or r->>'coverage'<>'unreconciled' or jsonb_typeof(r->'budgets')<>'array' or r->'details'->>'forecast_units' is not null then raise exception 'prescriptive missing-history gate';end if;
end$$;
select 'passed: prescriptive request exposes budget context but refuses missing-history forecast' result;
rollback;