# LOXADA Third — Data Warehousing, OLAP and Business Analytics BPO
2026-12-11 | v0.3 logical analytical requirements | Academic emphasis: Data Warehousing / BI
User clarified that DW/BI, OLAP cubes and analytics are especially important. Treat as first-class business capability (M15), not optional UI charts. This document specifies business questions, candidate grains, dimensions, measures, cube behavior and validation; it is NOT a physical schema, SQL implementation, database provider decision or claim that data already exists. Decisions P12 and relevant commercial policies must be ratified before implementation. Use actual operational events, not fabricated statistics or independent dashboard data.

## 1. Analytical circulation
Operational activity -> capture authoritative facts/events -> validate and integrate -> retain historical analytical information -> dimensional model and subject-area cubes -> authorized OLAP and analytics -> evidence-linked decision -> authorized execution -> outcome measurement. Keep OLTP integrity and analytical workloads separate logically; decide physical topology later. HQ receives authorized conformed analytical facts/aggregates from three departments; departments retain operational responsibility. Do not assume a common customer identity across independently registered departments. Cross-department analyses by source work/IP, department and period are legitimate where rights and identity mappings are verified.

## 2. Who analyzes what
| Role | Analytical scope | Decisions supported |
|---|---|---|
| HQ-EX | Enterprise and departmental financial, operational, market and investment performance; authorized detail and cross-department work analysis | Budget allocation, risk, investment, adaptation/merchandising, policy, evaluation |
| HQ-TA | Technical health, incidents, integrations, availability, latency, capacity, resource costs, recovery | Prioritize remediation, capacity, release and security action; technical not unrelated customer/financial detail |
| ML-AD | Sales and readership by work/edition/format/medium, supplier, rights, stock, physical fulfillment, finance, accounts | Acquire, release, price, replenish, resolve problems |
| AN-AD | Views, viewers, watch time/completion, availability, subscriptions, retention, licensing/commission costs, finance, supplier/accounts | License or renew, commission, release, improve access/retention |
| ME-AD | Sales, margin, product/variant inventory, procurement, supplier and delivery performance, returns, finance/accounts | Source, price, replenish, discontinue, improve fulfillment |
| ML-AU | Own authorized work/instalment readership, sales and compensation | Plan future work, correct supplied content, reconcile earnings |
| ML-PU | Own covered publications, deliveries, permitted sales/readership and settlement | Renew/offer supply, fulfill and reconcile contracts |
| AN-LI | Own licensed scope usage and compensation where permitted | Licensing/renewal, delivery and reconciliation |
| AN-PC | Own production orders, acceptance, compensation and contractual performance | Fulfill obligations, quote and resolve disputes; no studio analytics |
| ME-WS / ME-CS | Own orders, delivery/acceptance, amounts and settlements | Fulfillment, future quotations, reconciliation; no internal manufacturing analytics |
| ML-RE / AN-SU / ME-BU | Own reading/viewing/purchase history, access and billing; not full commercial BI | Personal activity/decisions |

All five administrative roles need genuine multidimensional analysis and all four analytics types in their legitimate domains. Supplier analytical capability should support permitted relevant decisions, not artificially require every analytic type for every supplier. Consumers should not receive commercial OLAP simply to inflate feature count.

## 3. Proposed warehouse subject areas and fact grains
One declared grain per fact. Never join incompatible fact tables in a way that multiplies measures; aggregate to common grain first. The table is a logical bus matrix candidate, not physical tables; star schemas generally provide a clear first design, with snowflaking only where hierarchy maintenance/analysis justifies it. Shared conformed dimensions should support drill-across, not a single giant fact table. Facts listed separately to protect measure correctness.
| Subject | Candidate atomic grain | Relevant dimensions (subject to source scope) | Candidate facts/measures |
|---|---|---|---|
| Publication acquisition/sales | One acquired order line / unit offer | Date, department, Reader within ML, work, edition, format, medium, commercial offer, order/channel | Quantity, gross line amount, discount, recognized net sale, cost when available; refunds modeled separately |
| Merchandise sales | One purchased SKU/order line | Date, department, Buyer within ME, product, variant, franchise/category, offer, delivery region, order/channel | Quantity, gross amount, discount, net sales, cost of goods where allocated |
| Subscription billing | One billed subscription period/transaction line | Billing date, plan/version, department, Subscriber within AN, period, channel | Charged amount, discounts, recognized revenue under policy; separate cash events |
| Payment/refund | One authoritative money event (charge, capture, refund, settlement etc.) | Event date, department, type, provider/channel, currency, status, linked obligation | Confirmed amount, fees, reversal amount; event identity prevents duplication; allocation bridge only if needed |
| Reading engagement | One qualifying reading event or session (choose explicit grain during modeling) | Event date/time, work, installment, edition/format, entitled Reader within ML, device category if justified | Qualified read, duration/engagement if actually recorded; distinct readers and completion derived by defined rules |
| Anime engagement | One qualifying playback event or session (explicit grain needed; separate raw playback events and derived sessions if necessary) | Event date/time, title, season, episode, authorized Subscriber within AN, plan/version, audio/subtitle, device category if justified | Qualified view, watch duration, completion indicator, actual playback errors; distinct viewers derived |
| Subscription state | One subscription or subscriber per reporting date at defined cutoff (periodic snapshot); separately lifecycle event per activation/renewal/cancel/expiry | Snapshot/event date, plan/version, subscriber cohort, department | Active eligible count, renewal/cancel/expiry counts, tenure; snapshots not additive across time |
| Supplier commitment | One accepted commitment line (agreement/PO/commission/version at relevant event) | Commitment date, department, supplier/type, acquisition type, work/product/variant, initiative, currency | Agreed qty, committed cost, effective amount and due scope; avoid summing superseded versions |
| Supplier delivery/acceptance | One actual receipt/acceptance line or asset event at its own grain | Delivery/acceptance date, department, supplier, commitment, item/asset, source/condition | Received, accepted, rejected quantities at compatible units; lead time, defect/correction counts; asset vs physical quantities distinct |
| Supplier payable/settlement | One contractual obligation line or actual settlement event, separately allocated where needed | Due/payment date, department, supplier, agreement, obligation type, currency | Payable, adjustment, paid amount and outstanding balance; do not double count obligation and cash |
| Inventory movement | One actual stock movement by SKU/edition and stock disposition/location if applicable | Event date, department, SKU/edition, movement type, source commitment or fulfillment reference | Quantity in/out, valuation/cost under P08, adjustment quantity |
| Inventory snapshot | One SKU/edition per location or defined department stock scope per day | Snapshot date, department, SKU/edition, category/franchise, condition/location | On hand, allocated, reserved, available, incoming (explicit nonoverlap rules), inventory value; not additive across dates |
| Fulfillment | One shipment line or lifecycle event; optional accumulating snapshot per order line with milestone dates | Order/dispatch/delivery date roles, department, SKU/edition, carrier, region, order line | Ordered/fulfilled quantity, lead time, on-time flag, shipping cost where allocated; count distinct orders separately |
| Returns/support | One return line or support case/interaction event at separate grain | Open/resolve date, department, product/work/plan, issue category, outcome, affected reference | Returned qty, remedy cost, case count, resolution time; refund cash stays in payment fact |
| Availability/rights | One eligible title/episode/offer availability interval or daily snapshot | Date/window, department, work/edition/episode, territory if appropriate, medium, reason | Available time, eligible/released/ready state; not count of independent views |
| Account lifecycle | One registration/eligibility/activation/restriction event; optional role/day snapshot | Date, department, role, cohort, participation status | Count events, active accounts at cutoff; distinct person only within verified identity scope |
| Investment/governance | One authorized initiative/commitment event or defined initiative-period outcome; link to actual financial and operational facts | Date, source/executing department, source work/IP, initiative/type, decision/version | Authorized amount, expected outcome/forecast, committed/actual cost from relevant facts; actual measures from proper grain |
| Technical service and incident | One technical measurement/probe/event; separate one incident lifecycle record and resource-usage interval | Time, system/department, service/component, environment, incident type/severity, release/integration | Probe success, error counts, request volume, latency distribution, downtime, incident recovery duration, resource cost/usage |

Never sum orders from order lines without distinct IDs or defined allocation. Never repeat full order shipping cost on every line without allocation. Never sum episodes' distinct viewers to obtain title viewers. Never count paid transaction and refund as two unrelated positive revenue items. Never sum inventory balances over time. Never treat incoming or supplier stock as Loxada sellable stock. Subscription revenue is plan/period revenue; title-level attribution if used must be explicitly modeled as estimate, not direct sales. No public consumer access to warehouse-wide facts.

## 4. Conformed dimensions and hierarchies
| Dimension | Hierarchy / properties | Important constraints |
|---|---|---|
| Date/time | Year > quarter > month > day > hour when needed | Explicit reporting timezone (Asia/Manila proposed); event timestamps preserve actual offset/UTC; distinguish order, payment, release, delivery and settlement dates; no ambiguous month without year |
| Department/system | Enterprise > HQ / MangaLightNovel / Anime / Merchandise | HQ consolidated scope; preserve source department; do not blend incompatible measures |
| Work/content | Work/title > season > episode for anime; work > edition > installment for publication as applicable | Manga and LN format and digital/physical medium are independent dimensions/attributes; chapter/volume membership can overlap; avoid invalid strict hierarchy |
| Product | Category/franchise > product > variant/SKU where valid | Multi-category/genre/franchise classification may be many-to-many; define attribution or distinct aggregation; no double-counted totals |
| Supplier | Supplier type > supplier > agreement/order | Actual supplier provenance; not a public product category; role and scope as-of fact |
| Customer/cohort | Department-scoped identity > permitted cohort or membership attributes | No unverified cross-department person deduplication; no unnecessary personal detail in cubes |
| Plan/offer | Plan or offer > version; price/terms effective interval | Preserve historical accepted terms and changes; not current price applied to old facts |
| Commercial process | Acquisition type, order/commitment, delivery and outcome | Distinguish offering, binding order, actual delivery, acceptance, release, paid and completed |
| Region/channel | Permitted geography, delivery region, payment/channel | Only collect necessary data; rights territories vs customer location different; privacy-safe aggregation |
| Technical | System > service/component, environment, release/integration, incident type | Production/isolated measurements not mixed; technical scope restricted |

Candidate slowly changing dimensions: maintain historical versions for meaningful plan/offer, supplier contract scope, classification, role/department and commercial terms where decisions require as-of reporting (Type 2 concept); typo correction may use current correction (Type 1) if no historical decision is affected. Explicitly choose per attribute; do not force Type 2 for every field. Dates and stable business keys support snapshots, late-arriving corrections and audit. Genre bridges or other many-to-many relationships require measure-specific deduplication or stated allocation, not naive joins.

## 5. OLAP cube design (logical)
Provide multidimensional querying over subject-area facts and conformed dimensions; materialized/precomputed aggregates may accelerate valid queries, but actual cube behavior and correctness matter, not implementation branding. Candidate cubes:
- HQ Enterprise Performance: compatible revenue/cost/payment/commitment, account and operational summaries by department/time, with drill-across to authorized subject facts; no invalid cross-fact row multiplication.
- HQ Investment/Governance: initiative, source work, executing department, status and date; expected vs actual outcome linked to underlying cubes.
- HQ Technical Operations: service/time/environment/release/incident measures and business journey health.
- Manga Sales & Readership: separate sales and reading measures at compatible grains, work/edition/format/medium/time; drill-across rather than blindly join purchases and sessions.
- Anime Consumption & Subscription: playback, unique viewers, completion, availability and subscription measures with distinct grains; drill-across on common scope where legitimate.
- Merchandise Sales & Inventory: SKU/product/category/time, sales, movements and snapshot measures; don't multiply by joining all movements and sales.
- Shared Supply, Fulfillment & Finance subject areas: supplier/contract/item/time/department with separate commitments, deliveries, settlements and logistics facts.
Scoped supplier views use same validated measure definitions and filters; not separate inconsistent data silos. Logical cube count is candidate, not a final number of pages/databases.

Required operations:
| Operation | Example | Acceptance |
|---|---|---|
| Slice | Fix the Time dimension to November 2026; examine views by title/episode | One dimension fixed to a value; qualifying view definition visible |
| Dice | Select anime title A and November 2026, or titles A/B, selected genres and Nov–Dec | All selected criteria combine consistently; multidimensional subset correct |
| Drill-down | Year -> quarter -> month -> day; title -> season -> episode | Scope retained, child measures reconcile where additive; distinct measures recalculated |
| Roll-up | Day -> month -> quarter -> year or episode -> title | Aggregation appropriate to measure and hierarchy; no sum of distinct viewers/balances |
| Pivot | Rows = title, columns = month; swap orientation or change dimensions | Same filtered dataset, totals remain correct for selected measure |
| Drill-through / drill-across | Investigate supporting authorized detail or compare sales and stock by compatible SKU/period | Authorized evidence, compatible grains and no duplicated rows |
| Compare | Current vs prior month/year, same exposure period | Explicit comparator and partial-period handling; zero baseline/missing data distinguished |
| Export | Export filtered cube/report | Same scope, measure definitions, timestamp and authorization; accessible table and correct formatting |

Illustrative acceptance dataset for Anime (fictional test fixture, not actual Loxada data):
November: episode 1 has viewers U1,U2,U3 (4 qualifying views, 45 watch minutes); episode 2 has U1,U3 (3 views, 35 minutes). Title total = 7 qualifying views, 80 watch minutes, 3 unique viewers (NOT 5). December: episode 1 has U2,U4 (2 views, 20 minutes). Slice November, then select title (a combined selection/dice) -> 7 views; drill episode -> 4 and 3; roll-up -> 7; distinct title viewers -> 3; pivot episodes x months -> values unchanged; filter November and episode 2 -> 3 views/2 distinct viewers; export matches. Actual qualifying-view rule still P12, not asserted by fixture.

## 6. Measure semantics and proposed metric glossary
| Measure | Proposed definition/aggregation | Decision |
|---|---|---|
| Qualified views/reads | Count deduplicated qualifying events under P12; define qualifying threshold, seeking/repeat behavior and event/session identity | Popularity, acquisition, release |
| Unique viewers/readers | Distinct scoped identities for selected period/scope; recalculate, non-additive | Reach and audience |
| Watch time | Sum validated elapsed viewing duration, exclude invalid duplicates; cap/sanitize according to approved measurement rule | Engagement and capacity |
| Completion rate | Eligible completed viewing/reading units / qualified starts at compatible grain and cohort; recompute numerator/denominator, show sample | Content quality/engagement |
| Active subscribers | Distinct valid active subscription holders at explicit cutoff per policy; snapshot semi-additive | Retention and revenue planning |
| Renewal rate/churn | Defined eligible renewal or starting cohort denominator, period and reason categories; separate failed billing vs deliberate cancel | Subscription improvement |
| Gross sales / net sales | Actual commercial line amounts; discounts, refunds, returns, revenue recognition and currency treatment follow approved policy; not cash collections | Financial performance |
| Cash collected / paid / refunded | Sum authoritative money events in consistent currency and time role, avoid duplicate provider events | Cash and settlement |
| Margin/contribution | Recognized net revenue minus applicable documented costs; distinguish COGS, fees, fulfillment and overhead; label missing cost coverage | Pricing/procurement/investment |
| Sell-through | Proposed net sold units / (opening eligible stock + received eligible units) for defined interval; confirm treatment of adjustments/returns and denominator before implementation | Replenishment/disposition |
| Stock available | Actual eligible on-hand less mutually exclusive commitments/non-sellable amounts per P08; snapshot at cutoff; incoming separate | Fulfillment/replenishment |
| Supplier on-time acceptance | Accepted/delivered eligible lines by agreed date / due eligible lines; explicit late/open definitions | Supplier selection |
| Order fulfillment time | Actual elapsed time from defined accepted order to fulfillment/delivery, compare same service context; report median/percentiles and eligible sample | Fulfillment |
| Cost/benefit/ROI | Defined actual incremental outcome and investment cost over agreed horizon; distinguish estimates, pending releases, incomplete costs and attribution | Executive investment |
| Availability/error rate | Valid service/critical journey probes or requests; define denominator and time windows; missing probes not success | Technical sustainability |

Additive measures (eligible event counts, quantities, currency-normalized amounts where compatible) sum over appropriate dimensions. Semi-additive balances sum across compatible items/locations but not time. Non-additive ratios, averages, distinct counts and percentiles must recompute from components or valid summaries. Never average averages without weighting or report divide-by-zero as infinite growth. Metric definition, grain, aggregation, source, owner, freshness, data quality and permitted scope documented before use. All numeric policies/targets remain proposed/open.

## 7. Four analytics types — practical, not decorative
| Account | Descriptive (what) | Diagnostic (why/investigate) | Predictive (what may happen) | Prescriptive (what action options) |
|---|---|---|---|---|
| Executive | Revenue, cost, commitments and department trends | Drill to business process/period and evidence for variance | Forecast departmental performance with uncertainty and baseline | Compare investment/budget alternatives, initiate authorized opportunity |
| Tech Admin | Availability, failure rate, incidents and resource usage | Correlate incidents, releases and affected journey | Capacity or recurrence risk forecast when enough valid history | Recommend mitigation, scaling, safe recovery/rollback options, human authorization |
| Manga Admin | Title/edition/format sales and readership | Examine rights/availability, conversion, price and fulfillment issues | Forecast title demand and physical stock requirements | Recommend acquisition/replenishment/release choices under rights/budget |
| Anime Admin | Title/episode views, subscriptions, completion and watch time | Analyze cohort, playback faults, availability and retention patterns | Forecast renewal demand, churn risk or view demand if data sufficient | Compare license renewals, acquisition and release choices with cost/rights |
| Merch Admin | Sales/margin, stock and delivery by SKU/period | Examine stockout, returns, suppliers and fulfillment delays | Forecast demand and lead-time shortage risk | Recommend reorder quantity/timing, disposition and supplier alternatives |

Supplier examples: own-work readership trend and authorized earnings analysis (Author), permitted publication/anime usage and renewal feasibility (Publisher/Licensor), own delivery and settlement performance (contractors and goods suppliers). Prediction only if adequate history and defined target; prescribe actionable options when relevant. No universal arbitrary analytics for consumers.
Diagnostics are evidence-based investigation; correlation is not causation. Predictions require minimum data criteria, baseline method, validation/backtesting, forecast version, horizon, uncertainty, model evaluation and stale/missing handling. Prescriptions must state constraints (rights, budget, stock, lead time, commercial policy) and rationale; decision-makers confirm before commitments. If history insufficient, clearly show not enough data, do not fabricate results or force an AI output. Record selected recommendation, reason, authority, execution and actual outcome; evaluate decision effectiveness.

## 8. Logical warehouse ingestion and quality BPO
1. Capture authoritative operational events with stable source business identity, event time, effective time, department, scope and outcome; distinguish attempted from confirmed. Source operational system remains authoritative.
2. Extract/integrate incremental records and authorized history; retain source lineage and batch/watermark status. Choose ETL/ELT and physical design later. Handle corrections, late-arriving events, replay and deduplication.
3. Validate keys, grain, units/currency, temporal scope, classifications, entitlement/rights and expected row/amount reconciliation. Quarantine invalid/ambiguous records with actionable owner, never silently fabricate values.
4. Resolve conformed dimensions and historical versions. Preserve explicit unknown/not applicable instead of treating missing data as zero.
5. Publish validated fact/cube results with refresh cutoff and freshness per department; maintain reproducible reporting snapshot/revision and audit.
6. Compare warehouse aggregates to source totals using same grain/scope/time role; alert on discrepancies, isolate affected reports, correct/reprocess safely and preserve historical report revision.
7. Enforce authorized row/aggregate access, drill-through/export permissions, minimum necessary personal data and retention; supplier sees own contractual scope; department sees its scope; HQ authorized enterprise scope; Tech Admin does not inherit commercial access.
8. Control analytics workload so heavy queries don't break operational transactions. Define refresh SLA, backfill, retention, historical coverage, dimension mapping, access and recovery policies during architecture, not by assumption.

## 9. Mandatory acceptance scenarios
- Title November view question: slice/dice/drill/roll/pivot with correct year and retained selection; separate distinct viewers, watch time and views; fixture above passes.
- Publication sales by month x genre x format x medium: correct eligible line grain and multi-genre treatment; total doesn't double count.
- Merchandise stock balance at month end vs movement during month: correct last eligible snapshot and summed movements, no sum of daily balances.
- Revenue up while cash falls: separate recognized revenue, cash and outstanding commitments, reconcile money events.
- Subscription cohort analysis: correct renewal/churn denominator, actual availability and plan terms; no title revenue attribution as fact.
- Supplier agreement with 100 units and 70 accepted, 10 rejected, 20 not received: financial and delivery measures reflect terms and actual evidence; no unsupported payable.
- Cross-department adaptation: source work -> Executive evidence -> initiative -> rights/authorized production -> delivered anime -> actual viewing and commercial outcome; no duplicated investment cost across cubes.
- Technical dashboard: missing probe vs healthy, root cause incidents vs symptoms, percentiles from suitable distribution, isolated vs production; actual affected business impact.
- Late source correction and duplicate provider event: idempotent ingestion, corrected report revision, no false revenue/entitlement/count.
- Authorized filtering and export: no leakage across role, supplier or department; access checked server-side at query/export/drill.
- Prediction: backtest against baseline, disclose uncertainty and horizon or insufficient history; no fictitious forecast.
- Prescription: trace evidence, constraints, human decision and actual outcome; no autonomous binding PO.
- Accessibility: OLAP controls usable on mobile/keyboard, readable charts and underlying data table, clear filter scope and loading/errors, no meaningless dashboard metrics.

## 10. Next phase boundary
Consolidation establishes analytical business needs and conceptual dimensions/facts, not final star/snowflake schema, SQL, physical cube engine, warehouses per deployment, refresh schedule or infrastructure selection. During data architecture create grain-first fact/dimension designs, bus matrix, dimensional diagrams, data lineage, metric contracts, OLAP test data and source-to-warehouse mappings; during Puksaan validate every measure and dimension against real decisions. Establish accepted policies P12 and others before affected implementation. Data warehousing and BI are core deliverables of the academic project; operational accuracy and analytical correctness must both pass.
