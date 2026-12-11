# What–Why Puksaan — Data Warehousing, OLAP and analytics
2026-12-11 | v0.4 analytical review | Academic priority: Data Warehousing / BI
Read ../consolidation/BI.md and ../decisions.md. This review retains genuine DW, dimensional modeling, OLAP and four analytical types as first-class requirements. It strengthens measure semantics and source evidence, not a physical schema or live-data claim. Logical cube/fact groupings remain candidates; exact grain, dimensional diagrams, ETL/ELT implementation, refresh schedules and infrastructure follow architecture.

## 1. Grill the analytical architecture
| What | Why | Verdict / requirement |
|---|---|---|
| Operational transaction data | Authoritative evidence for acquisition, fulfillment, finances and consumption | Retain. Capture business outcomes and stable identity when actual activities occur. Do not rely on a dashboard-only counter. |
| Historical warehouse | Comparable historical analytics, cross-department integration and decisions | Retain, core. Warehouse must retain meaningful historical facts and as-of dimensions, not simply expose current OLTP rows or charts. Logical separation from operational authority; physical topology deferred. |
| ETL/ELT | Integrate consistent source records and reconcile changes | Retain, core. Incremental ingestion with lineage, checkpoints, idempotent reprocessing, late events, quality checks, quarantined exceptions, refresh coverage and authorized publication. |
| Dimensional model | Accurate multidimensional queries and understood grain | Retain, core. Separate sales, money events, consumption, commitments, stock snapshots/movements, etc. A star design is a candidate, not a reason to force a single fact or arbitrary snowflake. Declare grain and aggregation before modeling. |
| Conformed dimensions | Compare compatible facts/department performance | Retain. Time, department, permitted commercial categories and other shared business semantics. Stable source keys and verified entity mapping; no global identity assumptions. |
| OLAP cubes | Real multidimensional analysis | Retain, core. Functional subject-area cubes/semantic measure sets with dimensions/hierarchies; not static charts renamed cubes. Must support slice/dice/drill-down/roll-up/pivot, with correct aggregation and role scope. Cube engine/storage choice deferred. |
| Separate physical warehouse per role/cube | No established business need | Reject automatic multiplication; decide logical/physical topology based on security, workload, consistency, cost and constraints later. |
| Four analytics types | Academic and business decisions | Retain all five admin roles. Distinct analytical purpose and outputs; not four identical dashboard tabs. Forecast only with sufficient validated data, uncertainty and evaluation; prescription = constrained decision support. |
| Full commercial BI for consumers | Not a consumer duty | Reject. Their own progress/history/transactions serve personal consumption. |
| Full enterprise analytics for suppliers | Exceeds contract scope | Reject. Provide meaningful scoped multidimensional analyses for own works/contracts as legitimate. Author, Publisher, Licensor may need substantive publication/viewership and settlement analysis; other suppliers need delivery/contract/payment measures. Exact permitted usage depends on agreement/privacy. |
| AI everywhere, auto-generated decisions | Does not itself prove analytics | Reject. No invented causality, predictions or autonomous commitments. Evidence, method, assumptions and constraints required. |
| Data export and saved reports | Repeatable evidence and practical analysis | Conditional on actual role need. Scope and authorization checked at export; recorded cutoff/metric version. No unnecessary raw PII or giant exports. |

## 2. Cube-by-cube decision justification
The seven proposed subject families are logical groupings, not seven required physical cubes/databases/pages. Multiple facts at incompatible grain must stay separate; drill-across uses compatible aggregated keys.
| Subject family | Real analytical questions | Retain/revise |
|---|---|---|
| Enterprise performance | Which department has improving net sales/margin, cash or obligations? Which needs corrective action? | Retain compatible financial/operational measures with conformed date/department and comparable periods. No global sum of views + reads + sales as meaningless engagement. Do not treat account totals as unique enterprise persons. |
| Investment and governance | Did the commissioned anime or merchandise investment meet approved objective? What remains committed? | Retain link to initiative, baseline, approved scope, cost and actual outcome. Do not duplicate acquisition costs or fabricate title-specific subscription revenue. |
| Technical operations | Which service failures affect critical journeys? Where is capacity risk? | Retain technical time/service/environment/component dimensions, request/probe metrics and incident lifecycle distinct. Scope technical only; do not expose unrelated financial data. |
| Manga sales and readership | Which works/editions/genres/formats/medium sell or are read? Where is demand or access constrained? | Retain separate sales vs reading grain, distinct readers, fulfillment and availability. Sales of physical books do not establish physical reading activity. |
| Anime consumption and subscriptions | November title views; episode completion, watch time, reach, subscriber retention, licensed availability | Retain distinct consumption, subscription billing/state, rights and availability facts. No naive sum distinct viewers or direct revenue per title. |
| Merchandise sales and inventory | Which variants sell? What's available now vs incoming? What should be replenished? | Retain separate sales, movements and snapshots. Stock and margin calculations require real units/cost and time scope. |
| Supply, fulfillment and finance | Which suppliers deliver on time? What commitments/payables/refunds remain? | Retain separate agreement, actual delivery/acceptance, obligations, cash and logistics facts. Scope supplier or department; no double-counted invoices/payments or combined physical and digital quantity. |

## 3. Fact-grain Puksaan
Do not create facts because fields exist. Each fact must correspond to a real event, observation, commitment or controlled snapshot supporting a question. The following review uses candidate business grains; physical modeling must decide exact grain per fact. Each must declare stable identity, event/effective date(s), source department, applicable dimension keys, lineage and correction semantics.
| Candidate fact | Why / minimum evidence | Prevent |
|---|---|---|
| Publication sales line | Actual eligible order/offer unit line, accepted price/discount, quantity, date and outcome | Count chapters and volumes as identical quantities; count cancelled attempts as completed sales; double-count overlapping bundle |
| Merchandise sales line | Actual order/SKU/qty/offer, historical terms and commercial outcome | Multiply whole order shipping by each line; current catalog price applied to historical sale |
| Subscription billing line | Actual accepted plan/version, billing interval and amount/recognition policy | Treat all billing as paid or all paid as active; allocate title revenue as fact |
| Payment/refund event | Authoritative provider/verified payment identity, event type, amount/currency/reference, status/effective time | Count duplicate webhook or failed attempt as confirmed cash; double count refund and adjustment |
| Reading event/session | Authorized digital work/edition/installment and qualified engagement under metric definition | Infer reading from purchase; infer physical book consumption without evidence; progress reset erasing reads |
| Playback event/session | Actual authorized title/season/episode/version, qualifying playback/duration, stable event/session identity | Seek or retry automatically counted as completed view; overcount heartbeat, replay or parallel sessions |
| Subscription lifecycle/snapshot | Actual activation, renewal, cancel request, expiry and eligible interval; distinct subscriber vs subscription grain | Treat cancellation request as immediate expiry; sum daily active counts |
| Supplier commitment line | Accepted current version and effective obligation, rights/quantity/unit/amount and source | Include nonbinding offering/quote, superseded version or canceled scope in current commitments |
| Supply receipt/acceptance | Actual item/asset received/inspected/accepted with distinct outcome and date | Transfer/upload = acceptance; physical qty inferred from files; accepted count duplicated per correction |
| Payable/settlement | Agreed terms, actual obligation trigger and adjustments, confirmed money allocation | Assume accepted supply automatically equals full payable regardless of advance/terms; pay twice |
| Inventory movement | Actual movement/adjustment/return by SKU/edition/base unit, effective time and reason | Create stock from PO/photo/invoice/refund; combine quantities without unit conversion |
| Inventory snapshot | Actual defined cutoff by item and stock scope; nonoverlap stock categories | Sum balances across time; missing snapshot treated zero; sum warehouse aggregate and location detail together |
| Fulfillment | Actual shipment line or accumulating order-line lifecycle with milestones defined | Dispatch equals delivered; split shipment multiplies order totals |
| Return/support | Actual case or return line, reason, outcome and timing; separate money events | Every message counted as new case; refund alone = returned item; zero resolution time for open case |
| Availability/rights interval | Actual eligible authorized/released/ready interval and restriction reason | Entire calendar month assumed available; double-count overlapping licenses |
| Account lifecycle/snapshot | Actual role eligibility/activation/restriction events and as-of state | Registration = active consumer; distinct users across separate departments; sum snapshots over days |
| Initiative and governance | Actual decision/version, authorized amount, objective and source/evaluation link | Count preliminary requests as spend; sum same cost in initiative and department facts |
| Technical measurements/incident | Actual valid probe/request/event, duration/error/incident scope and environment | Missing probe = healthy, repeated symptoms = separate root incidents, average of percentiles |

If one candidate groups multiple grains (event vs session, state vs event, shipment vs order lifecycle), explicitly separate them in data architecture or choose one declared grain for each. Do not build mixed-grain fact rows. Many-to-many dimensions (genre, franchise, rights, edition-content mappings) require explicit membership and aggregation/attribution rules.

## 4. Metric Puksaan and ownership
Each measure needs a business question, grain, source, numerator/denominator, time role, aggregation rule, permission scope, owner, freshness and quality rule. P12 remains open for exact event qualification/targets; proposed rules below are not final commercial/accounting policies.
| Measure | Who needs it / decision | Aggregation and guard |
|---|---|---|
| Qualified views and reads | Anime/Manga Admin, scoped rights holder/Author, Executive relevant trend | Count deduplicated qualifying events under approved P12; define repeat, seek, threshold, session and invalid traffic. Distinguish event count from unique people and progress. |
| Unique viewers/readers | Admin/authorized supplier reach | Distinct scoped identities across current selected interval; recompute at parent grain, never sum distinct children. No cross-dept dedup without verified legitimate identity. |
| Watch/reading duration | Engagement, content and capacity | Sum validated elapsed activity, not seek offset; overlapping concurrent sessions and stale heartbeats require explicit policy. No fabricated offline/physical reading duration. |
| Completion rate | Identify engagement/content issues | Recalculate from eligible completions / qualifying starts at compatible grain and cohort; show counts/sample and undefined denominator. Separate user mark-unwatched/restart from historical evidence. |
| Active subscribers/accounts | Subscription and participation planning | Distinct applicable person or subscription at defined cutoff (label which). Semi-additive; not sum over time. Eligible account does not equal active consumption. |
| Renewals/churn | Anime Admin/Executive subscription performance | Defined eligible renewal/start cohort and interval, reason categories and actual expiry; compare like periods. Do not classify pending payment or future cancel as immediate churn. |
| Gross/net sales and recognized revenue | Department and HQ finances | Use policy-defined amounts and recognition dates. Preserve original gross, discounts and adjustments; refunds per approved accounting treatment, avoid double deduction. Separate currency conversion and source amount. Missing policy/cost not invented. |
| Cash collected/paid/refunded | Finance and cash planning | Sum confirmed money events with sign/type and consistent currency/time; separate pending/failed/chargeback; do not equal recognized revenue. |
| Gross margin/contribution | Pricing, procurement and investment | Applicable documented costs, consistent grain, coverage and allocation; no gross profit from missing costs. Label gross margin vs contribution vs net profit distinctly. |
| Budget/commitment/payable/balance | Executive/department authority and supplier settlement | State at effective cutoff and version; do not sum current balances over time or treat commitments as cash. |
| Sell-through/stock availability | Merchandise/Manga physical replenishment | Defined units and interval; clarify opening, receipts, net sold, returns/adjustments; denominator > 0. Snapshot at cutoff; incoming separate. |
| Stockout/exposure | Interpret low sales/views correctly | Actual availability intervals/days and reason; not simply count zero-sale days. |
| Supplier delivery/acceptance rate | Procurement decisions, own supplier obligations | Due lines/units defined, distinguish on-time dispatch vs receipt vs acceptance; open overdue lines included appropriately, digital vs physical units separate. |
| Fulfillment/exception duration | Operational efficiency | Actual timestamp differences for comparable stage; open cases censored/excluded explicitly, rates with denominators; no average-of-averages. |
| Investment outcome/ROI | Executive decision evaluation | Defined cost and attributable incremental result/horizon, baseline/uncertainty; no title-level subscription revenue asserted without valid attribution model. |
| Availability/error rate, latency percentiles | Tech Admin | Valid probes or requests denominator, actual distribution or mergeable summaries for percentiles; missing observations not zero errors; production separate from test. |

Reject unjustified public catalog/product counts, arbitrary engagement scores, vanity supplier metrics, universal BI widgets, and charts with no decision. Administrative counts are allowed when they support legitimate account/operational analysis. Diagnostic claims must be evidence-supported; missing source event -> unknown/coverage warning, not zero.

## 5. Dimension and hierarchy Puksaan
- Time: year > quarter > month > day (hour only relevant e.g. playback/technical). Explicit reporting year and cutoff; Asia/Manila proposed. Order date, payment date, release date, receipt date and recognition date are role-playing time contexts, not interchangeable. Compare partial months fairly.
- Department: enterprise -> source system/department. Conform definitions where comparable; do not force Manga sales units and Anime views into common numerical measure.
- Anime: title -> season -> episode where valid, specials/movies modeled without invented hierarchy; title/episode/version and availability independent. Distinct viewers recomputed on roll-up.
- Publication: work, format (manga/LN), medium (digital/physical), edition and actual installment scope; chapter/volume membership can overlap. Do not force chapter always belongs to exactly one volume or treat medium as format.
- Merchandise: product -> variant/SKU; category/franchise are classifications, potentially multi-valued, not always strict parent. Variant-specific price/stock.
- Supplier and acquisition: actual source supplier/type, agreement/order and effective scope; no automatic work-level attribution of all sales to every supplier with overlapping rights. Use actual commercial provenance/approved allocation.
- Plan/offer/version: historical effective terms, not overwrite past facts with current price. Meaningful SCD Type 2 where historical decision needs it; Type 1 for appropriate corrections; explicit as-of semantics.
- Customer/cohort: department-scoped identity and justified cohort/attributes; do not collect demographics just for cube richness. Aggregate suppression/privacy where required; authorized drill-through only.
- Region/channel: only actual necessary delivery/rights/reporting geography; delivery address not freely exposed; territory rights not equivalent to user region.
- Technical: system/service/component/environment/release/time; isolated probes and load tests not production business events.
- No arbitrary extra dimension to make a visually attractive cube. Every hierarchy must support meaningful roll-up. Many-to-many membership needs distinct aggregation or defined allocation; disclose totals behavior.

## 6. Functional OLAP acceptance (not static chart mockups)
| Operation | Test and required behavior |
|---|---|
| Slice | Fix Time = Nov 2026; leave other dimensions selectable. Result uses actual qualifying records in that interval, report time role explicit. |
| Dice | Select title A/B, genre and Nov/Dec; all criteria combine with declared within-dimension semantics. Empty result vs missing data separate. |
| Drill-down | Year->quarter->month->day and anime title->season->episode where valid; retained filters and current measure, parent scope preserved. |
| Roll-up | Recompute compatible sums, distinct counts, ratios and snapshots correctly; no averaging averages. |
| Pivot | Swap rows/columns or select alternative dimensions; same filtered measure and scope, not recompute unrelated dataset. |
| Drill-through | Show authorized supporting facts with correct grain/lineage, restricted sensitive detail. Not universally all raw records. |
| Drill-across | Compare compatible fact aggregates at shared date/item/department grain; no row multiplication. |
| Export and comparisons | Selected measures/dimensions/filters, period and cutoff preserved; fixed vs rolling periods and partial period explicit. Export authorization rechecked. |

An OLAP workspace needs measure selection, valid dimensions and levels, actual period controls, meaningful filter semantics, clear axis/row-column arrangement, underlying data table, relevant visualization, freshness and definitions. Do not require user to configure cube before simple question. Provide useful default analytical views and drill/pivot controls; not separate setup gate or static charts. Labels must tell what filter affects; one global period where justified, local overrides explicit. Responsive/accessible table and controls. No decorative 3D cube required to prove analytical cube; if a cube visualization used educationally, it must reflect actual measure/dimensions and aid understanding.

## 7. Four analytics types — reject fake implementations
| Type | Required output | Reject |
|---|---|---|
| Descriptive | Correct historical measure and selected scope with source freshness | Hardcoded example totals presented as actual |
| Diagnostic | Investigable factors, supporting evidence/drill-through and limits; e.g. low views while rights unavailable | Unsupported causal assertion or AI guessing why |
| Predictive | Defined target/horizon and adequate history, baseline, validated forecast/backtest and uncertainty | Invented forecasts from insufficient data, using future information in training, same chart called prediction |
| Prescriptive | Alternatives or recommendation with constraints (rights, budget, stock, lead time, authority), assumptions, human decision and outcome | Automated binding order, unexplained "best" decision, generic tips not tied to analysis |

All five administrative roles need each type in an appropriate domain: Executive (enterprise and investment), Tech Admin (reliability/capacity), Manga Admin (sales/readership/demand), Anime Admin (viewing/retention/acquisition), Merch Admin (sales/stock/replenishment). Supplier scoped analytics only as justified and contract permitted; no artificial four-type requirement for contractor. Baseline statistical/rule methods may suffice; machine learning is not required merely to demonstrate analytics. Predictive/prescriptive capability can be demonstrated with explicitly labeled controlled fixtures for academic tests, but production views must show actual data or honest insufficient-data result. Do not seed fake production metrics. Forecast evaluation should use as-of historical training inputs, compare to baseline, disclose limitations. Recommendations can start an initiative or acquisition draft, never bypass M05.

## 8. Ingestion and evidence quality Puksaan
Retain minimum source events for each required fact; accepted state transitions and observed consumption/technical events, not every arbitrary UI click. Use stable identity and source lineage, business effective/event time and ingestion time as needed. Distinguish corrections/reversals from duplicates. Reconcile source totals by same time role/currency/grain, check referential validity, duplicates, dimensions and scope. Handle late arrival and history backfill without overwriting prior decision evidence; publish completeness/freshness and corrected report versions. Quarantine invalid events and route responsible owner; never silently discard or turn missing feed into zero. Warehouse access/export scoped separately from transactional permissions; analytical result cannot mutate operational facts. No unnecessary personal identifiers, secret data or raw messages in warehouse. Capacity controls keep OLAP workloads from starving checkout/playback. Choose physical pipeline, scheduler, refresh SLA, retention, backfill and topology later (P12/P13/P11).

## 9. Minimum analytical validation fixtures (fictional only)
A. November anime A: episode 1 views 4, distinct U1/U2/U3, 45 minutes; episode 2 views 3, distinct U1/U3, 35 minutes. Title = 7 views, 3 unique viewers, 80 min. December fixture episode 1 views 2, distinct U2/U4, 20 min. Slice Nov -> 7, dice Nov/ep2 -> 3, drill 4+3, roll-up 7 (distinct 3), pivot invariant. Combined Nov-Dec unique = 4. Explicit test qualification assumed only for fixture.
B. Inventory SKU day 1 balance 10, day 2 balance 7 after 3 sold: month-end balance 7, movement -3; never 17. Missing day 2 snapshot = unknown unless valid as-of reconstruction policy, not zero.
C. Two sales order lines ₱100 each and one order shipping ₱50: line sales ₱200, whole order shipping ₱50, not ₱100. Two independent playback facts joined to same title must not multiply line sales.
D. Same title assigned two genres and three qualifying views: unfiltered total 3, each genre membership can show 3, combined distinct OR = 3, not 6. Totals across overlapping categories nonadditive unless documented allocation. Explain.
E. Two cohorts: 2/2 and 1/8 renewals -> combined 3/10 = 30%, not unweighted average 56.25%. Zero denominator = undefined. Open periods marked incomplete.
F. Source sends same confirmed ₱100 event twice, then correction/reversal of actual money event: duplicate not extra cash; correction changes appropriate scope, preserve historical version; reconcile. Do not equate cash with revenue without policy.
G. Department feed missing November: display unknown/partial coverage, not zero; enterprise total marked incomplete, with known subtotal if appropriate.
H. Different release exposure: title A available 30 days, B available 3; use valid comparable period/exposure measure where question demands; raw totals not claim weaker demand.
I. Forecast from short history insufficient -> explicit insufficient-data state. Controlled test dataset adequate -> backtest baseline, actual forecast/horizon/uncertainty and constrained recommendation; user chooses/records decision, no binding automatic PO.
J. Supplier drill-through/export only own covered titles/contracts; cross-role/department access blocked; Tech Admin can see technical impact but not unrelated consumer data.
K. One successful viewer event retried, then deliberate rewatch: dedup same event, distinct qualifying new event under P12; progress reset does not erase historical fact. 
L. Investment source manga -> adaptation initiative -> actual authorized order/cost -> accepted anime -> actual release/viewing; separate financial cost, views and explicitly estimated attribution. No duplicated acquisition cost across cubes.
M. Actual title/period/episode filter retains selection across drill and pivot; exports and displayed totals reconcile; mobile keyboard accessibility and no unnecessary chart-only presentation.

## 10. Verdict and gates
DW/OLAP/four analytics are retained as essential BPO. 7 subject families and candidate grains/dimensions are justified at logical level but exact fact designs, metric qualification, ownership, freshness, permissions and physical architecture remain pending. No claim of a functioning cube engine or production facts. P12 must resolve definitions, grain, time/currency, coverage, data-quality and forecast evaluation; P06/P08/P10 affect financial/inventory/authority, P11 privacy, P13 pipeline operations, P01–P05/P07/P09 commercial behavior. Targeted gap tests in gaps.md. A successful chart or query is not sufficient: reconcile facts, aggregation, role scope and decision loop end-to-end.
