# Research-derived failure scenarios — 60 adversarial design tests
2026-12-11 | Synthetic Loxada cases derived from research.md; not executed tests. C01–C12 are the consolidated control IDs in consolidation.md. Many cases intentionally stress prior warehouse scenarios under concurrent or partial failure rather than claim unique features. All P01–P13 policies remain in force.

## Concurrency and integrity
| ID | Failure injection / business scenario | Controls | Required observable result |
|---|---|---|---|
| RF01 | ME: 2 concurrent buyers reserve final SKU | C01/C03 | Barrier-start both transactions; one valid reservation only; stock nonnegative; rejected attempt not sale. |
| RF02 | HQ: 2 independent orders each fit budget but sum exceeds it (write skew) | C01/C02 | Serialize on shared authority or serializable predicate; combined commitments never exceed limit. |
| RF03 | ML: two Admins edit same catalog version | C01/C02 | Second stale revision conflicts; no lost update; history retains accepted terms. |
| RF04 | AN: two workers renew same paid period | C01/C03 | One verified payment allocation and extension; no overlapping duplicate interval. |
| RF05 | ME: two multi-SKU carts lock A/B in opposite order | C01/C09 | Canonical lock order; deadlock victim retries whole local transaction within bound; no partial cart allocation. |
| RF06 | All: count eligibility, then another transaction inserts qualifying row (phantom) | C01/C02 | Enforce aggregate invariant in transactional scope; test actual predicate under simultaneous inserts. |
| RF07 | ME: cancellation and dispatch execute concurrently | C01/C04 | Only valid transition wins; dispatch evidence retained; after dispatch route appropriate remedy instead of cancellation. |
| RF08 | All: same delivery accepted by two staff simultaneously | C01/C03 | One acceptance effect per item/version; stock/payable changes once. |
| RF09 | HQ: reviewer loses privilege between opening case and accepting it | C01/C12 | Recheck actual authority at commit; no invalid approval or self-review. |
| RF10 | AN: rights expire during scheduled release or playback token issuance | C02/C12 | Validate effective scope at action; bounded authorized media access; no newly unauthorized grant. |
| RF11 | ML: two separate offers include already purchased chapter, bought concurrently | C01/C03 | Prevent unintended overlap of valid entitlement purchases; reconcile any confirmed excess payment. |
| RF12 | ME: stock count and dispatch occur between count observation and correction | C01/C04 | Record count cutoff and intervening movements; adjustment uses correct version, no silent overwrite. |

## Distributed transactions and payments
| ID | Failure injection / business scenario | Controls | Required observable result |
|---|---|---|---|
| RF13 | ME: provider charges successfully but HTTP request times out | C03/C04 | Unknown state; retrieve provider outcome using durable reference; never automatically charge anew. |
| RF14 | AN: same webhook delivered twice with same event ID | C03/C05 | Authenticate and dedup event, exactly one local activation effect. |
| RF15 | AN: distinct webhook event IDs describe same confirmed charge | C03/C05 | Dedup business effect by authoritative object/operation identity, not only delivery ID. |
| RF16 | ML: refund event received before charge event | C04/C05/C06 | Link eventual provider objects; no lost refund; coverage unresolved until reconciliation. |
| RF17 | ME: order commits but server crashes before event publish | C05 | Atomic local durable change/event or equivalent recoverable CDC; eventually publish once semantically. |
| RF18 | ME: publish succeeds, worker crashes before acknowledgment | C03/C05 | Replay allowed; consumer commits dedup marker and local effect together; no duplicate fact. |
| RF19 | AN: provider idempotency key expires before late retry | C03/C04 | Persistent internal operation key and provider lookup; no blind new provider charge. |
| RF20 | HQ: refund authorized but provider call fails repeatedly | C04/C09 | Authorization persists, actual refund not recorded until verified; scoped retry/reconciliation or human escalation. |
| RF21 | ME: reservation expires, provider later confirms payment after stock sold | C01/C04 | No negative stock; valid alternative or approved compensation; retain real charge and refund separately. |
| RF22 | All: network partition between HQ and department during approval | C02/C04 | No new commitment using unverifiable scope; already valid delegated local authority may proceed if policy supports; later reconcile. |
| RF23 | All: compensation itself fails after partial cross-service success | C04/C09 | Durable pending remedy and retry identity, no false completed state or destructive rollback of concurrent work. |
| RF24 | All: forged or wrong-account webhook looks like paid event | C03/C12 | Validate signature, account/environment/object and amount/currency, quarantine mismatch; no unauthorized fulfillment. |

## Temporal and dimensional correctness
| ID | Failure injection / business scenario | Controls | Required observable result |
|---|---|---|---|
| RF25 | ME: stale cache shows 500, current price 650 before acceptance | C02/C08 | Source version revalidation and renewed consent; accepted old valid order retains 500. |
| RF26 | ML: chapter sale effective Nov, loads after December genre revision | C06/C07 | Resolve historical dimension key as of business effective date; as-published vs restated distinct. |
| RF27 | AN: retroactive correction inserts missing historical rights interval | C06/C07 | No automatic retroactive legal entitlement; approved correction restates only affected facts/availability and retains lineage. |
| RF28 | ME: product dimension arrives after sale | C06/C07 | Hold or unknown/inferred key with explicit coverage, resolve without duplicating fact. |
| RF29 | HQ: event at local month boundary arrives next month | C06 | Use actual business timestamp and named date role; late arrival does not change period. |
| RF30 | AN: session crosses midnight; qualification after midnight | C06/C07 | Count one view at qualification instant; split valid elapsed duration if measurable; document coverage. |
| RF31 | ML: accepted title renamed while source work already referenced by adaptation | C02/C07 | Stable source ID, verified aliases, preserve actual historic name when needed. |
| RF32 | AN: plan version effective intervals accidentally overlap | C01/C02 | Reject conflicting effective versions for same scoped plan; exactly one applicable accepted plan. |
| RF33 | ME: two SCD rows effective on same instant after concurrent updates | C01/C07 | Validate nonoverlap and unique effective identity; deterministic as-of lookup, no doubled rows. |
| RF34 | All: source clock is wrong or timestamp absent | C06/C10 | Quarantine or mark uncertain time, retain ingestion time separate; no guessed business dates. |
| RF35 | HQ: past report corrected after executive approved investment | C06/C10 | Retain original cutoff/metric version and restated report; decision evidence not rewritten. |
| RF36 | ME: decimal rounding across split refunds gives total exceeding original | C01/C02/C04 | Exact minor-unit amounts, defined rounding/allocation remainder, cumulative cap verified under concurrency. |

## ETL and data quality
| ID | Failure injection / business scenario | Controls | Required observable result |
|---|---|---|---|
| RF37 | All: initial snapshot and incremental change stream overlap | C05/C08 | Establish consistent boundary, source keys and dedup; no missing or duplicated source transactions. |
| RF38 | All: ETL sink commits, checkpoint fails; rerun batch | C03/C08 | Idempotent sink writes, checkpoint only after durable commit; counts stable. |
| RF39 | All: checkpoint advances before sink writes are durable | C08/C10 | Fault injection must show no lost data; transactional checkpoint or recoverable verified replay boundary. |
| RF40 | All: incremental extraction uses only updated_at > last timestamp; same-time rows arrive | C06/C08 | Stable cursor/tie-breaker or overlap/reconcile; no row lost at boundary. |
| RF41 | All: a hard-deleted source record never appears in incremental feed | C07/C08 | Explicit tombstone/change feed or reconciliation; distinguish legitimate privacy deletion from historical fact loss. |
| RF42 | All: source schema adds required field before warehouse compatibility | C08/C09 | Version contract, compatible migration sequence, quarantine invalid records; freshness marked degraded. |
| RF43 | All: CDC slot stalls and retained WAL threatens disk (if CDC chosen) | C08/C09 | Monitor lag and storage, pause/resnapshot with verified boundary; protect OLTP availability. |
| RF44 | All: one malformed event repeatedly blocks ingestion partition | C08/C09 | Quarantine poison record, retain evidence and owner; unaffected work proceeds; report incomplete scope. |
| RF45 | HQ: one department sends same local order ID as another | C05/C07 | Namespaced keys distinguish facts; no cross-department dedup. |
| RF46 | HQ: warehouse fact count matches source but money totals differ | C08/C10 | Reconcile counts AND amounts/qty/status/coverage by comparable grain and time; quarantine discrepancy. |
| RF47 | All: dimension type change breaks numeric parsing, silently truncates amounts | C02/C08/C10 | Validate types/ranges/minor units; reject precision loss and surface incomplete totals. |
| RF48 | All: restored backup predates already confirmed provider charges | C04/C08/C09 | Replay/reconcile authoritative external events and downstream effects; no double charge or missing legitimate obligation. |

## Analytics, availability and security
| ID | Failure injection / business scenario | Controls | Required observable result |
|---|---|---|---|
| RF49 | HQ: join sales line with two payments and three consumption sessions | C07/C10 | Aggregate facts separately; original line amount counted once; no sixfold fanout. |
| RF50 | AN: pivot sums episode-level distinct viewers | C07/C10 | Recompute distinct from eligible keys or valid distinct summary; 3+2 may equal 3 title uniques. |
| RF51 | ME: dashboard mixes yesterday stock snapshot with current movement total | C06/C10 | Explicit cutoff and coherent report vintage; closing stock reconciles to movement. |
| RF52 | HQ: one source missing, dashboard replaces null with zero | C08/C10 | Show known subtotal and incomplete coverage, not false enterprise total. |
| RF53 | ME: ranking changes after category/date filter but cached top-N persists | C10/C12 | Rank after scope/filter; cache key includes auth, measure, period and report version; ties preserved. |
| RF54 | HQ: forecast model accidentally trains on data corrected after prediction date | C06/C11 | As-of training cutoff; chronological holdout, preserve original forecast; no leakage. |
| RF55 | ME: prescriptive reorder ignores incoming stock or budget | C02/C11 | Recommendation constraints use verified inputs, uncertainty; revalidate actual commitment, human authority. |
| RF56 | All: slow OLAP exports consume database pool and checkout fails | C09/C10 | Bound query workload, priority/concurrency/timeouts, separate resources logically; checkout survives measured stress. |
| RF57 | All: outage recovery triggers thousands of retries simultaneously | C03/C09 | Backoff+jitter, bounded concurrency/queue and retry budget; drain backlog at safe rate; reconcile. |
| RF58 | All: deployment changes event schema and exhausts CPU | C08/C09 | Staged rollout, compatibility/performance checks and safe rollback; verify journeys and data after. |
| RF59 | All: supplier export contains another supplier's facts due to shared cache | C10/C12 | Server authorization for query, export and cache; scoped keys, deny unauthorized detail. |
| RF60 | All: permission revoked during long report/export job | C09/C12 | Recheck authority at retrieval/publication and as appropriate while executing; no stale access or unauthorized file. |
