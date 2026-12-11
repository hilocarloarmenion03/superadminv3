-- P12 transparent diagnostics and chronological baseline. Forecasts represent observed delivered demand, not unconstrained demand.
create function loxada_dw.analyze_merchandise_history(p jsonb) returns jsonb language plpgsql set search_path=pg_catalog as $$
declare mode text:=p->>'analysis';st date:=(p->>'start')::date;en date:=(p->>'end')::date;sku text:=nullif(p->>'sku','');sid bigint;rev loxada_dw.period_revision;series numeric[];i integer;mae_ma numeric:=0;mae_naive numeric:=0;forecast numeric;model text;cells jsonb;details jsonb;mid date;first_units numeric;last_units numeric;first_returns numeric;last_returns numeric;first_accept numeric;last_accept numeric;
begin
 if mode not in('diagnostic','predictive') or st is null or en is null or en<st or en-st>1096 or sku is null or length(sku)>128 then raise exception 'choose exact SKU and valid period';end if;
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled;
 select * into rev from loxada_dw.period_revision r where r.source_id=sid and r.period_start=st and r.period_end=en+1 and r.reconciled_at is not null and (nullif(p->>'revision_id','') is null or r.id=(p->>'revision_id')::uuid) order by r.captured_at desc,r.id limit 1;
 if rev.id is null then return jsonb_build_object('analysis',mode,'measure','fulfilled_units','row','none','column','none','coverage','unreconciled','cells','[]'::jsonb,'limitation','A reconciled exact period is required.');end if;
 if not exists(select 1 from loxada_dw.period_revision_member m join loxada_dw.fact_order_line o on o.inbox_id=m.inbox_id join loxada_dw.dim_sku s on s.sku_sk=o.sku_sk where m.source_id=sid and m.revision_id=rev.id and s.sku_key=sku) then return jsonb_build_object('analysis',mode,'measure','fulfilled_units','row','none','column','none','coverage','reconciled_snapshot','revision_id',rev.id,'captured_at',rev.captured_at,'cells','[]'::jsonb,'limitation','No accepted order history for this SKU in the sealed interval.');end if;
 if mode='diagnostic' then
  if (en-st+1)%2<>0 or en-st+1<14 then raise exception 'diagnostic requires equal periods of at least seven days';end if;
  mid:=st+(en-st+1)/2;
  select coalesce(sum(f.quantity) filter(where f.day<mid),0),coalesce(sum(f.quantity) filter(where f.day>=mid),0) into first_units,last_units from loxada_dw.fact_fulfilled_sale f join loxada_dw.period_revision_member m on m.inbox_id=f.inbox_id and m.source_id=sid and m.revision_id=rev.id join loxada_dw.dim_sku s on s.sku_sk=f.sku_sk where f.source_id=sid and s.sku_key=sku;
  select coalesce(sum(f.quantity) filter(where f.day<mid),0),coalesce(sum(f.quantity) filter(where f.day>=mid),0) into first_accept,last_accept from loxada_dw.fact_order_line f join loxada_dw.period_revision_member m on m.inbox_id=f.inbox_id and m.source_id=sid and m.revision_id=rev.id join loxada_dw.dim_sku s on s.sku_sk=f.sku_sk where f.source_id=sid and s.sku_key=sku;
  select coalesce(sum(f.quantity) filter(where f.day<mid),0),coalesce(sum(f.quantity) filter(where f.day>=mid),0) into first_returns,last_returns from loxada_dw.fact_stock_movement f join loxada_dw.period_revision_member m on m.inbox_id=f.inbox_id and m.source_id=sid and m.revision_id=rev.id join loxada_dw.dim_sku s on s.sku_sk=f.sku_sk where f.source_id=sid and s.sku_key=sku and f.movement_kind='return';
  select jsonb_agg(jsonb_build_object('row',v.label,'column',c.label,'value',c.amount::text,'facts',0,'rank',null) order by v.idx,c.idx) into cells from (values (1,'Accepted units',first_accept,last_accept),(2,'Delivered units',first_units,last_units),(3,'Restocked returns',first_returns,last_returns)) v(idx,label,a,b) cross join lateral (values(1,'Earlier',v.a),(2,'Later',v.b),(3,'Change',v.b-v.a)) c(idx,label,amount);
  details:=jsonb_build_object('earlier_start',st,'earlier_end',mid-1,'later_start',mid,'later_end',en,'interpretation','Different event time roles; observed change is not proof of cause.');
 else
  if en-st+1<>112 or extract(isodow from st)<>1 then raise exception 'forecast requires exactly sixteen complete Monday–Sunday weeks';end if;
  select array_agg(qty order by week_no) into series from (select w week_no,coalesce(sum(f.quantity),0)::numeric qty from generate_series(0,15) w left join (select f.day,f.quantity from loxada_dw.fact_fulfilled_sale f join loxada_dw.period_revision_member m on m.inbox_id=f.inbox_id and m.source_id=sid and m.revision_id=rev.id join loxada_dw.dim_sku s on s.sku_sk=f.sku_sk where f.source_id=sid and s.sku_key=sku) f on f.day>=st+w*7 and f.day<st+(w+1)*7 group by w) x;
  if (select sum(x) from unnest(series[1:12]) x)=0 then return jsonb_build_object('analysis',mode,'measure','fulfilled_units','row','none','column','none','coverage','reconciled_snapshot','revision_id',rev.id,'captured_at',rev.captured_at,'cells','[]'::jsonb,'limitation','Insufficient delivered demand in the twelve training weeks.');end if;
  for i in 13..16 loop
   mae_ma:=mae_ma+abs(series[i]-(series[i-1]+series[i-2]+series[i-3]+series[i-4])/4);
   mae_naive:=mae_naive+abs(series[i]-series[i-1]);
  end loop;
  mae_ma:=mae_ma/4;mae_naive:=mae_naive/4;
  if mae_ma<mae_naive then model:='four-week moving average';forecast:=(series[13]+series[14]+series[15]+series[16])/4;else model:='last-week naive';forecast:=series[16];end if;
  select jsonb_agg(jsonb_build_object('row',to_char(st+(w-1)*7,'YYYY-MM-DD'),'column','Delivered units','value',series[w]::text,'facts',0,'rank',null) order by w) into cells from generate_series(1,16) w;
  details:=jsonb_build_object('model',model,'forecast_units',round(forecast,2),'forecast_start',en+1,'forecast_end',en+7,'training_weeks',12,'holdout_weeks',4,'moving_average_mae',round(mae_ma,2),'naive_mae',round(mae_naive,2),'selected_mae',round(least(mae_ma,mae_naive),2),'interpretation','One-week delivered-demand forecast. Four held-out errors are limited empirical uncertainty, not a confidence interval. Stockouts can suppress observed demand.');
 end if;
 return jsonb_build_object('analysis',mode,'measure','fulfilled_units','row','none','column','none','start',st,'end',en,'coverage','reconciled_snapshot','revision_id',rev.id,'captured_at',rev.captured_at,'cells',cells,'details',details,'fact_count',rev.event_count);
end$$;
revoke all on function loxada_dw.analyze_merchandise_history(jsonb) from public,anon,authenticated,service_role;
CREATE OR REPLACE FUNCTION loxada_dw.query_merchandise(p_query jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog'
AS $function$
declare measure text; axis_row text;axis_col text;period_start_value date;period_end_value date;sku_filter text;customer_filter text;rank_mode text;rank_n integer;sid bigint;result jsonb;grp_count bigint;latest timestamptz;staged bigint;quarantined bigint;rev loxada_dw.period_revision;
begin
 if p_query->>'analysis' in ('diagnostic','predictive') then return loxada_dw.analyze_merchandise_history(p_query);end if;
 if jsonb_typeof(p_query) is distinct from 'object' or length(p_query::text)>4000 or exists(select 1 from jsonb_object_keys(p_query) k where k not in ('measure','row','column','start','end','sku','customer','rank','n','revision_id','analysis')) then raise exception 'invalid query';end if;
 measure:=p_query->>'measure';axis_row:=coalesce(p_query->>'row','month');axis_col:=coalesce(p_query->>'column','none');period_start_value:=(p_query->>'start')::date;period_end_value:=(p_query->>'end')::date;sku_filter:=nullif(p_query->>'sku','');customer_filter:=nullif(p_query->>'customer','');rank_mode:=coalesce(p_query->>'rank','none');rank_n:=coalesce((p_query->>'n')::integer,10);
 if measure is null or measure not in('fulfilled_minor','fulfilled_units','fulfilled_orders','fulfilled_buyers','accepted_minor','cash_collected','cash_refunded','cash_net','stock_returned','stock_net','stock_received','stock_dispatched') or axis_row not in('none','day','month','quarter','year','sku','customer') or axis_col not in('none','day','month','quarter','year','sku','customer') or (axis_row=axis_col and axis_row<>'none') or period_start_value is null or period_end_value is null or period_end_value<period_start_value or period_end_value-period_start_value>1096 or rank_mode not in('none','top','bottom') or rank_n not between 1 and 100 or coalesce(length(sku_filter),0)>128 or coalesce(length(customer_filter),0)>128 then raise exception 'unsupported query';end if;
 if rank_mode<>'none' and (axis_row not in('sku','customer') or axis_col<>'none') then raise exception 'ranking requires one SKU/customer axis';end if;
 if measure in('cash_collected','cash_net') and (axis_row in('sku','customer') or axis_col in('sku','customer') or sku_filter is not null or customer_filter is not null) then raise exception 'cash not allocated to these dimensions';end if;
 if measure like 'stock_%' and (axis_row='customer' or axis_col='customer' or customer_filter is not null) then raise exception 'stock not customer-scoped';end if;
 select source_id into strict sid from loxada_dw.source_registry where namespace='merch-v3-classroom' and enabled and environment='classroom';
 if nullif(p_query->>'revision_id','') is not null then
 select * into strict rev from loxada_dw.period_revision where source_id=sid and id=(p_query->>'revision_id')::uuid and reconciled_at is not null and loxada_dw.period_revision.period_start=period_start_value and loxada_dw.period_revision.period_end=period_end_value+1;
 else
 select * into rev from loxada_dw.period_revision pr where pr.source_id=sid and pr.period_start=period_start_value and pr.period_end=period_end_value+1 and pr.reconciled_at is not null order by pr.captured_at desc,pr.id limit 1;
 end if;
 select max(applied_at),count(*) filter(where applied_at is null) into latest,staged from loxada_dw.inbox where source_id=sid;
 select count(*) into quarantined from loxada_link.event_quarantine where source_namespace='merch-v3-classroom';
 with f as (
 select f.day,s.sku_key,c.customer_key,o.order_key,case when measure='fulfilled_units' then f.quantity::numeric else f.net_minor::numeric end value
 from loxada_dw.fact_fulfilled_sale f join loxada_dw.fact_order_line o on o.inbox_id=f.order_line_inbox_id join loxada_dw.dim_sku s on s.sku_sk=f.sku_sk join loxada_dw.dim_customer c on c.customer_sk=f.customer_sk
 where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and measure in('fulfilled_minor','fulfilled_units','fulfilled_orders','fulfilled_buyers')
 union all select f.day,s.sku_key,c.customer_key,f.order_key,f.net_minor::numeric from loxada_dw.fact_order_line f join loxada_dw.dim_sku s on s.sku_sk=f.sku_sk join loxada_dw.dim_customer c on c.customer_sk=f.customer_sk where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and measure='accepted_minor'
 union all select f.day,null,null,null,f.signed_minor::numeric from loxada_dw.fact_money f where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and measure in('cash_collected','cash_net') and f.kind='charge'
 union all select f.day,case when measure='cash_refunded' then s.sku_key end,case when measure='cash_refunded' then c.customer_key end,o.order_key,case when measure='cash_refunded' then -f.signed_minor::numeric else f.signed_minor::numeric end from loxada_dw.fact_customer_refund f join loxada_dw.fact_order_line o on o.inbox_id=f.line_inbox_id join loxada_dw.dim_sku s on s.sku_sk=o.sku_sk join loxada_dw.dim_customer c on c.customer_sk=o.customer_sk where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and measure in('cash_refunded','cash_net')
 union all select f.day,s.sku_key,null,null,case when measure='stock_dispatched' then -f.quantity::numeric else f.quantity::numeric end from loxada_dw.fact_stock_movement f join loxada_dw.dim_sku s on s.sku_sk=f.sku_sk where f.source_id=sid and (rev.id is null or exists(select 1 from loxada_dw.period_revision_member rm where rm.source_id=sid and rm.revision_id=rev.id and rm.inbox_id=f.inbox_id)) and measure like 'stock_%' and (measure='stock_net' or (measure='stock_received' and f.movement_kind='receipt') or (measure='stock_returned' and f.movement_kind='return') or (measure='stock_dispatched' and f.movement_kind='dispatch'))
 ), scoped as (
 select *,case axis_row when 'day' then day::text when 'month' then to_char(day,'YYYY-MM') when 'quarter' then to_char(day,'YYYY')||'-Q'||extract(quarter from day)::text when 'year' then to_char(day,'YYYY') when 'sku' then sku_key when 'customer' then customer_key else 'Total' end row_key,
 case axis_col when 'day' then day::text when 'month' then to_char(day,'YYYY-MM') when 'quarter' then to_char(day,'YYYY')||'-Q'||extract(quarter from day)::text when 'year' then to_char(day,'YYYY') when 'sku' then sku_key when 'customer' then customer_key else 'Total' end col_key
 from f where day between period_start_value and period_end_value and (sku_filter is null or sku_key=sku_filter) and (customer_filter is null or customer_key=customer_filter)
 ), grouped as (
 select row_key,col_key,case when measure='fulfilled_orders' then count(distinct order_key)::numeric when measure='fulfilled_buyers' then count(distinct customer_key)::numeric else sum(value) end val,count(*) fact_count from scoped group by row_key,col_key
 ), ranked as (
 select *,rank() over(order by case when rank_mode='bottom' then val else -val end) competition_rank from grouped
 ), selected as (select * from ranked where rank_mode='none' or competition_rank<=rank_n)
 select count(*),jsonb_build_object('measure',measure,'row',axis_row,'column',axis_col,'start',period_start_value,'end',period_end_value,'population','observed facts only','coverage',case when rev.id is null then 'unreconciled' else 'reconciled_snapshot' end,'revision_id',rev.id,'captured_at',rev.captured_at,'last_applied_at',latest,'staged_events',staged,'quarantined_events',quarantined,'fact_count',(select count(*) from scoped),'cells',coalesce((select jsonb_agg(jsonb_build_object('row',row_key,'column',col_key,'value',val::text,'facts',fact_count,'rank',case when rank_mode<>'none' then competition_rank end) order by case when rank_mode='none' then 0 else competition_rank end,row_key,col_key) from (select * from selected order by case when rank_mode='none' then 0 else competition_rank end,row_key,col_key limit 2001) x),'[]')) into grp_count,result from selected;
 if grp_count>2000 then raise exception 'result too large; narrow query';end if;
 return result;
end$function$;;
