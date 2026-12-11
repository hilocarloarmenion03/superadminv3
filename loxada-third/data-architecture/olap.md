# OLAP, semantic models and BI architecture v1.0
2026-12-11 | logical query contracts; FR-BI05–24, P12, AC06–09. Candidate ROLAP: relational stars plus governed measure/dimension metadata and parameterized SQL. Actual cube/semantic tool selection and teacher-specific tool requirements pending. Not a dashboard-only solution, not a physical MOLAP claim. A cube here is a defined multidimensional model over declared fact grains, hierarchies, measures, allowed combinations and authorization, not a decorative graphic.

## Subject model catalog
| Model | Fact inputs (aggregate independently when multiple) | Valid dimensions/hierarchies | Measures and decisions |
|---|---|---|---|
| CU01 Publication commerce | F08–12,F19 | Date, dept, Reader, work/edition/format/medium, offer, SKU for physical | Accepted amount, fulfilled net sales, distinct fulfilled orders, acquired units; purchase demand; no chapter price attribution across bundle without rule |
| CU02 Publication readership | F20,F22,F31 | Date, Reader, work/edition/unit, format, asset, genre via bridge | Qualified reads, distinct readers, active time, completion and actual exposure; publication selection |
| CU03 Anime engagement | F21,F22,F31 | Date, Subscriber, title/season/episode, asset version, genre, plan when valid | Views, unique viewers, elapsed watch time, completion, exposure; acquisition/release decisions |
| CU04 Anime subscription | F13–15,F23–24,F18 | Date role, Subscriber, plan/version, renewal cohort, outcome | Billing, earned management revenue, active as-of, actual renewals/lapse, paid-unfulfilled; retention and plan decisions |
| CU05 Physical retail | F08–12,F27–29 | Date, Buyer/Reader scoped, product/edition/SKU, offer, region if justified | Fulfilled net sales, return adjustment, margin with cost coverage, order/qty, lead time; product and fulfillment decisions |
| CU06 Inventory | F25–26,F06–07,F04–05 as compatible | Date, SKU, stock scope, supplier only on actual receipt/commitment | Closing free/on hand/reserved/allocated, movements, cost, sell-through, expected arrivals; replenishment |
| CU07 Supplier acquisition and settlement | F04–07,F17,F30 | Date role, supplier, commitment/version, actual item/scope, currency | Accepted vs due, on-time delivery, current obligations/paid, costs; supplier performance. Supplier access restricted own contract, no individual consumers |
| CU08 Money and enterprise performance | F16,F17,F09–10,F14–15 (independent), F30 | Department, date role, currency, actual allocation scope if applicable | Confirmed cash in/out/net, recognized management revenue, outstanding; no direct join of cash and sales or arbitrary cross-dept totals |
| CU09 Participation and service | F01–03,F18,F32 | Department, role, cohort/date, issue/outcome, scoped customer only if legitimate | Registered/verified/activated distinct, invitation/eligibility rates, resolution, paid-unfulfilled |
| CU10 Governance | F05,F33–35,F41–42 | Budget scope, dept, initiative, period, approved metric | Authorized vs committed/exposure, actual outcomes vs baseline, forecast accuracy; no implied ROI |
| CU11 Technical and data quality | F36–40 | Service, environment, source, time, incident/issue class | Success numerator/denominator, latency distribution, incident count, recovery, freshness/coverage |
Models share underlying warehouse data. They do not imply 11 databases, 11 pages, or each role gets every model. FR-BI16 scoped supplier views use same governed measures; consumers own history only. HQ-TA CU11 plus necessary technical service evidence, no commercial customer rankings.

## Query contract
Authorized request: model ID; metric IDs and rule versions; date role/period/cutoff; row and optional column dimensions/levels; typed filter members; rank direction/N/population if applicable; sort/pagination; report revision or latest coherent cutoff; export/detail intent. Server resolves approved metadata and scope, rejects unsupported combinations (e.g., actual subscription revenue by title); bind values, allowlist dimensions/SQL expressions, no arbitrary SQL from UI. Apply auth before aggregation, rank, caching and export. Result: cells with measure unit and numerator/denominator when needed, scoped hierarchy keys and labels, total semantics, coverage/freshness, report revision, definition and limitations. Null/undefined is not zero. Cache scope includes role/department/resource/metric/filter/version/cutoff; revalidate permissions at retrieval. No hardcoded outputs or user-editable raw metric expressions in baseline.

## Measure registry examples (normative details in analytics-contract.md)
| Measure | Source and date role | Aggregation rule / guards |
|---|---|---|
| Accepted order amount | F08 order date | SUM accepted net_minor; exclude fees unless explicit; independent of delivery |
| Fulfilled net management sales | F09 fulfillment date + F10 adjustment effective date | UNION ALL compatible signed amounts then SUM; no negative sale from canceled unfulfilled order; exclude cash events; historical exact allocation |
| Cash collected/refunded/net | F16 confirmed effective date | Sum actual signed event types for specified direction; supplier payouts not customer refunds; net customer cash = receipts minus actual refunds/reversals; all-money net separately labeled |
| Distinct fulfilled orders | F09 positive actual fulfillment | COUNT DISTINCT scoped order ID; fully fulfilled order count separate lifecycle criterion; not sum line counts |
| Acquired reading units | F19 grant date | distinct actual unit per customer where required, no full offer amount repeated; unit types compatible |
| Qualified reads/views | F20/F21 qualification date | Count valid qualified sessions once; versioned threshold; no seek or retry; invalid coverage separate |
| Unique readers/viewers | F20/F21 | COUNT DISTINCT stable scoped customer BK, not dimension version SK or sum children |
| Active time | F22 actual segment date | SUM validated seconds; overlap dedup and coverage; no repeated session count per segment |
| Completion rate | F20/F21 | SUM completed eligible numerator / SUM measured qualified denominator; undefined denominator zero; report unknown coverage |
| Active subscribers | actual paid intervals or F24 cutoff | distinct eligible stable subscriber keys as of exact cutoff; never sum daily counts as people |
| Renewal/lapse rate | F23 eligible due cohort | actual renewal/lapse numerator / eligible due denominator; incomplete cohorts flagged; reactivation distinct |
| Earned subscription revenue | F14 service date + F15 approved adjustment date | signed allocated earned_minor; not F13 billing or F16 cash; no title attribution |
| Closing stock | F26 selected cutoff | latest valid as-of SKU/scope, sum compatible scope/unit only; missing snapshot not zero; do not sum over days |
| Sell-through | F25/F26 + F09/F10 eligible quantities | net sold / opening eligible + accepted receipts + documented eligible additions per P12; ratio recompute, denominator valid only |
| Gross margin | F09/F10 documented cost | net sales minus cost-at-sale/reversal; missing cost -> unknown, show coverage |
| On-time supply | F04/F07 due/acceptance | accepted on-time eligible due qty/line divided by total due cohort; open overdue retained, comparable units |
| Commitment exposure | F04 as-of version or F05 cumulative signed deltas | one agreed method reconciles other; paid amount not double deduction |
| Technical success rate | F36 valid observation | SUM successes / SUM eligible observations; missing expected probes coverage; latency percentile on valid distribution |
| Availability exposure | F31 | union eligible intervals intersecting period; not summed overlapping licenses |
| Forecast error | F41 issue vs actual target | preserve original issue/as-of cutoff; actual error evaluated later; no future leakage |

## Required OLAP actions and demonstration queries
- Slice: fix one dimension member, e.g. November 2026. Dice: select several members across date, category and SKU/customer; combined offer conditions same eligible source, multi-genre uses EXISTS. Drill down/roll up: Date year > quarter > month > day, Anime title > season > episode, Publication work > edition > unit where valid, Product > SKU. Recalculate distinct counts/ratios at each group level; week not strict month child. Pivot: reorder row/column keys, group at cell grain, totals recompute with measure semantics rather than summing distinct cells. Drill-across: aggregate each fact to common key grain separately then join aggregates (preserve unmatched coverage); no F09 × F16 × F21 raw joins. Drill-through: authorized contributing fact rows and source lineage, scoped identity lookup only if justified.
- Customer top/bottom: authorized commercial Admin chooses measure, period, filter, eligible purchaser/qualified participant vs all eligible registered cohort, N and direction. Rank AFTER filtered grouped values with SQL RANK (competition ranks), return all ties at cutoff, stable secondary display order. Join cohort to aggregated activity only when complete coverage proves zero. Missing coverage prevents definitive ranking; scoped stable customer BK, not real names by default. HQ may analyze authorized departmental ranks, not link same emails across departments.
- Query examples in demo.sql (isolated SQLite proof subset) and diagrams.md. Production engine must support equivalent actual SQL/semantic queries and verify against original fixtures. SQL GROUP BY + window functions suffice for baseline ROLAP; preaggregations optional after correctness/performance validation. Materialized distinct summaries require exact/reconcilable semantics, not naive summed counts.

## Role workspace and four analytics
| Admin | Descriptive / diagnostic | Predictive / prescriptive (with sufficient history) |
|---|---|---|
| Executive | compatible department revenue/cash/exposure, investigate initiative outcomes and incomplete feeds | enterprise demand/cash/cost trend forecasts; evaluate investment alternatives with budget/rights, authorized decision |
| Technical Admin | journey error/latency, incident and pipeline coverage; identify affected service/time/version | workload/lag forecasts; propose capacity or recovery action constrained by actual provider/cost, no commercial authority |
| Manga Admin | publication purchase/readership, medium/format, actual exposure, supplier terms | forecast demand for editions/reading units or engagement; propose procurement/content action with actual rights and cost |
| Anime Admin | views/retention/subscriber intervals, title exposure, plan cash/earned | forecast subscriptions or engagement; propose renewal/service/acquisition interventions with rights/budget, no unsupported title ROI |
| Merch Admin | SKU net sales, stockout/demand, returns and supplier delivery | forecast demand with chronological holdout; constrained replenishment recommendation/draft, human authorizes PO |

Use transparent baseline models per P12 (e.g. naive/moving average; compare held-out error, report horizon, uncertainty/coverage). Do not train on future corrected records unavailable at issue time. Prescriptive constraints evaluated from current authorized operational state before actual commitment. Classification/clustering/association rules conditional academic extension only; no LLM or big-data stack mandated. Data mining methodology and limitations in presentation.

## KPI, scorecard and report metadata
metric_definition(metric_id,version,model,grain,allowed_dimensions,date_role,unit,aggregation,qualification_rule,effective_window,owner); metric_target(target_id,metric/version,department/scope,period,target_value,unit,direction,approved_by,effective_window); report_revision(report_id,revision,query_scope,metric_versions,source_cutoffs,coverage,issued_at,artifact_ref if retained); forecast_issue and recommendation link actual decision/evaluation. Targets configurable only where actual business objective; no target = no fabricated red/green scorecard. Proposed scorecard examples on-time accepted supply, fulfillment timeliness, service success, qualified subscriber retention; exact targets unset. Dashboard KPI/visual choices based on question: line trend, bar compare/rank, table/pivot exact values, stacked only additive categories, scorecard actual vs target, evidence drill. Missing vs zero and partial periods visible. Custom Loxada UI plus at least one connected BI tool proposed for CLO07 demonstration; verify actual teacher rubric and supported connector/tool before selection. Dataset privacy and export permissions apply to external tool; isolated approved analytical view only, no production credentials embedded.

## Academic acceptance
Actual model definitions, data dictionary, query results and interactive five named operations, customer rank, reconciled SQL totals, report screenshots, meaningful interpretation and recommendation, governance tests. AC01–11 remains governing presentation checklist. No live dashboard or engine provisioned. Demo proof is not an entire implemented warehouse.
