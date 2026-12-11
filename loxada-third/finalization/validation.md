# Loxada Third — BPO finalization validation
2026-12-11 | v1.0 design-level validation, NOT live QA
Read policies.md and analytics-contract.md as controlling decisions. Reviewed each prior composite gate G01–G24 against the new policy baseline. "Covered" means the expected behavior has an explicit logical rule and test; it does not mean implemented, executed or verified in production. "Launch gate" means implementation requires configured values, evidence or provider/owner validation. All 538 original scenarios remain preserved; structural traceability verified in v0.4. Do not claim a new exhaustive independent semantic audit of every original row.

## Composite gates
| Gate | Walkthrough / expected result | Design disposition and remaining dependency |
|---|---|---|
| G01 Late payment after last-unit reservation | Reservation expires only after safe state check; verified late charge reconciles against actual availability; allocate only valid stock, otherwise authorized remedy and outstanding case. | Covered P07–09/P13; reservation window, provider verification, concurrency test. |
| G02 Price changes before payment | Accepted effective offer version is immutable; pending expired checkout revalidates and requires consent; verify reference, amount and currency against accepted version. | Covered P01/P04/P07; actual offer configuration and provider test. |
| G03 Concurrent spending | Both commitments check available authority and exposure atomically; only valid cumulative authorization can commit. | Covered P10; real delegation/budget, concurrency test. |
| G04 Sole Admin and independent assessment | No self-assessment; assign qualified delegated reviewer under existing roles; Executive separately authorizes; hold/escalate if unavailable. | Covered with mandatory launch gate: actual qualified independent reviewer staffing and delegation. |
| G05 Direct request / standing installment | Direct structured request does not require supplier catalog; Author independent proposal and authorized installments remain valid. | Covered P01/P05/P06; scope and contract tests. |
| G06 Duplicate submission / stale approval | Stable delivery identity dedups retry; correction version invalidates stale pending approval; accepted unaffected assets retained. | Covered M06–08/P05; version and concurrency test. |
| G07 Expired overlapping license | At release/access verify exact covered asset/version/time/territory across rights; valid alternative preserves eligible scope; existing promise exception if unavailable. | Covered P02/P04/P05; verified contract rights and remedy policy. |
| G08 Title renamed with two sources | Stable canonical work and separately tracked editions, source rights/commitments; no name-based merge; historic analytical scope preserved. | Covered P05/P12; entity resolution and dimensional history tests. |
| G09 Cheap S vs expensive M SKU | Same eligible variant satisfies all offer-level predicates; low price plus size M cannot use price from S. | Covered P07/P08/P12; actual search fixture. |
| G10 Partial supply | 100 expected, 70 accepted, 10 rejected, 20 missing; accepted stock +70 only, outstanding 30; due amount depends on actual accepted terms/advance. | Covered P06/P08; base-unit and payment tests. |
| G11 Refund without return + credit | Record confirmed refund and supplier credit independently; no stock increase until eligible actual return inspection; reconcile duplicate remedy. | Covered P06/P08/P09; actual accounting/return rules. |
| G12 Shared defective media | One root issue correction; preserve affected subscriber obligations and valid access; verified media correction and individualized remedy where owed. | Covered P04/P05/P09; service and customer remedy validation. |
| G13 Progress reset / late event | Explicit reset is user preference, stale sync cannot overwrite it; valid qualified session remains warehouse fact; retry dedup. | Covered P11/P12; actual telemetry and sync test. |
| G14 Many-to-many genre/rights | Base view counted once; genre overlaps declared nonadditive, rights attribution not automatic; only scoped supplier aggregate. | Covered P05/P12; dimensional bridge query tests. |
| G15 Renewal/cancel cutoff | Manual renewal, paid interval start-inclusive/end-exclusive; no future charge after nonrenewal, expiry only at actual end; active distinct at cutoff; cash/recognition separate. | Covered P04/P12; month-end, concurrency and cohort tests. |
| G16 Delayed ETL and correction | Missing coverage unknown, corrected fact revision separate from duplicate; reconcile source and preserve historical report snapshot. | Covered P12/P13; ETL implementation, refresh and recovery tests. |
| G17 Mixed-grain comparison | Aggregate compatible facts separately before drill-across; incompatible units not combined; balances as-of cutoff. | Covered P12; actual dimensional queries. |
| G18 Insufficient forecast | Report insufficient history, no invented prediction; validated baseline if eligible; recommendation nonbinding, human authority. | Covered P10/P12; backtest and decision workflow. |
| G19 Recovery backlog | Controlled replay with authoritative external state and current business eligibility; no duplicate money, stock or entitlement; business reconciliation separate from technical restore. | Covered P13 with dependencies across P04–09/P10; recovery/load/provider tests. |
| G20 Switch role in progress | Explicit active identity, scoped drafts and secure sessions; recheck links/exports, no data leakage. | Covered P11; permission and isolation tests. |
| G21 Locked-out customer | Safe identity recovery/contact without impossible purchase selection, verify before disclosure. | Covered P11/P09; recovery/abuse tests. |
| G22 Expired proposal / changed policy | Cannot bind stale terms; existing accepted commitments preserve historical terms; authorized material changes revalidate. | Covered P05/P07/P10; version/effective-date tests. |
| G23 Two adaptations, one denied | Separate rights, cost and authorized scope; denied initiative close/revise; other proceeds through its own department acquisition; trace actual outcome, not invented title revenue. | Covered P05/P10/P12; rights evidence and initiative linkage. |
| G24 Mobile, keyboard, bulk partial fail | Applicable tasks usable with scoped context, accurate loading, accessible controls and item-level failure/retry; no duplicate successful work. | Covered M14/P11/P13; actual accessibility/device/network test. |

## Additional targeted validation (synthetic)
| Test | Expected design result |
|---|---|
| CUST01 | Highest purchase amount C1 3500; lowest purchaser C3 850; include all eligible customers -> C4 0. Competition rank 1,2,2,4,5; top 2 includes both tied 1200 customers. |
| CUST02 | Separate department identities and scoped drill; supplier/Tech Admin customer-level commercial ranking denied. |
| CUST03 | Missing feed -> incomplete ranking, never zero by default; account registered after cutoff excluded. |
| CUST04 | Dedup retry, count separate qualifying rewatch, recompute distinct viewers; progress reset does not erase history. |
| PRICE01 | Effective plan V1 100 synthetic, V2 120 synthetic: accepted V1 bill/access retained; next renewal explicit V2 terms; no price configured means no purchase. |
| PRICE02 | Manual renewal extends actual paid end once, expired starts upon activation; Jan31 -> Feb28 -> Mar31 for contiguous nonleap month-end anchor; no duplicated provider event extension. |
| ANALYTICS01 | Different metric rankings differ; period and product predicates precede ranking; no automatic punitive customer action. |

## Prior 13 BI fixture review
A distinct viewer and episode roll-up, B inventory closing vs movement, C shipping grain, D genre overlap, E weighted renewal rates, F duplicate/reversal, G missing feed, H exposure comparability, I forecast insufficiency, J access scope, K replay/progress, L investment and M OLAP filter/pivot/export are retained with explicit rules in analytics-contract.md and policies.md. Implement actual tests from original fixtures. No claim of successful pipeline or cube query before implementation.

## Architecture handoff
Design coverage is established for the 24 identified gaps; unresolved parameter/provider/legal/accounting/staffing validation is explicitly assigned to implementation readiness, not hidden. Keep source scenario IDs and acceptance contracts as regression criteria. Validate secondary dependencies during detailed architecture and test planning; preserve original scenarios, do not silently drop unimplemented cases. The logical BPO may now be finalized as initial-release planning baseline. Physical schema, actual roles/permissions enforcement, integrations, metrics instrumentation, warehouse loading and operational tests remain next work. No application code, DB, deployments or production changes.
