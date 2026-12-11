# Scenario lab — Headquarters
2026-12-11 | BPO refinement v0.2 | Desk simulation, not production QA.
Trace role IDs to ../CBP.md and ../BPO.md. Each row: scenario and business activity; coverage (E=existing, R=refinement, N=new candidate); proposed optimized behavior incl. human/automatic boundary; observable acceptance condition. N does not mean verified missing from deployed software. Policies remain in ../decisions.md.

## HQ-EX Executive (12)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| EX01 | Compare November revenue in all departments | R | Normalize currency, period and revenue definition; show data freshness and incomplete periods; system aggregates, Executive interprets | Comparable periods use same definitions; missing feed never appears as zero |
| EX02 | Identify why Anime revenue fell | R | Drill from subscription revenue into acquisition, renewal, cancellations, failed payments and plan changes; distinguish evidence from inference | Totals reconcile to underlying events; no unsupported causal claim |
| EX03 | Popular manga may deserve anime adaptation | E | Start nonbinding initiative from work-level BI with source identity, evidence, objective and assigned Anime Admin | No retyping source title; no order before rights/authority |
| EX04 | Two departments propose expensive acquisitions together | N | Display available, committed and pending budget exposure; compare requests and reserve authorization capacity only at appropriate commitment | Concurrent approvals cannot exceed delegated limits without explicit authority |
| EX05 | Proposal has incomplete rights evidence | R | Return for specific missing evidence rather than full rejection; preserve original request and version | Revised proposal shows changes; old approval cannot authorize changed terms |
| EX06 | Executive approves an investment but supplier changes price | E | Invalidate or re-evaluate authorization if material change exceeds approved terms; route only affected revision | Old authorization cannot be applied outside its scope |
| EX07 | Executive wants to know whether investment paid off | R | Associate approved objective, expected cost/outcome, actual commitment/expenditure, commercial results and evaluation period | Follow from initiative to deliverable and outcome; do not treat estimated title-level revenue as fact |
| EX08 | Department report has not refreshed | N | Indicate source freshness, reporting cutoff, coverage and last successful synchronization; retry asynchronously within system | Stale or partial report clearly distinguished; no duplicated metrics on refresh |
| EX09 | Exceptional refund needs urgent decision | R | Present consolidated independent assessment, transaction evidence, amount, authority, unresolved questions and requested resolution | No self-approval; authorization alone does not mark refund paid |
| EX10 | Executive changes policy affecting existing orders | N | Evaluate effective date, affected commitments and grandfathered obligations before adoption; preserve prior terms | Existing orders retain valid terms unless lawfully amended |
| EX11 | Executive is reviewing several risks | R | Group risks by business impact, accountable party and outstanding action; link mitigation to evidence and decision | Each actionable risk has owner and resolution criteria; no redundant dashboard |
| EX12 | Department rejects or cannot execute assigned initiative | N | Capture feasibility reason and alternatives; return to Executive for revise/defer/close rather than endlessly pending | Initiative reaches explicit outcome with history; no unauthorized order |

## HQ-TA Technical Administrator (12)
| ID | Scenario / CBP | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| TA01 | Payment provider outage creates hundreds of errors | E | Correlate events into service incident, preserve affected transactions, prioritize impact | One actionable underlying incident with traceable impacted records |
| TA02 | Provider recovers after outage and queued work surges | R | Controlled replay, bounded concurrency, retry backoff, deduplication and reconciliation; Tech Admin can pause unsafe replay | Recovery does not create duplicate charges or overwhelm service |
| TA03 | Public site works but authenticated checkout fails | N | Synthetic journey checks separate health of catalog, auth, checkout and fulfillment; use isolated probes, never fake real financial transactions | Business-critical degradation is visible even when homepage is healthy |
| TA04 | New release breaks chapter reader | E | Show affected release and health regression; authorized rollback plus entitlement/reading state compatibility check | Service restored without losing valid purchases or progress |
| TA05 | Database restore could revert confirmed payments | R | Identify recovery point and impacted external events; coordinate replay and business reconciliation before declaring recovery complete | Provider confirmations reconcile; no duplicate benefit or lost obligations |
| TA06 | Staff member changes responsibility or leaves | R | Revocation workflow, privilege inventory, sessions/keys review and accountable verification | Revoked access cannot continue sensitive actions; records preserved |
| TA07 | Suspicious privileged activity | R | Correlate audit events; isolate affected credentials/permissions; escalate business impact; restrict sensitive detail | Authorized investigator can trace activity; affected departments know actionable impact |
| TA08 | Media delivery costs rise sharply | N | Compare traffic, storage and cost trends with real capacity limits; alerts and recommendations, no uncontrolled destructive cleanup | Identify cause and safe mitigation; do not delete required assets |
| TA09 | Integration credentials expire or rotate | N | Inventory integration ownership/expiry where available; staged rotation and verification; no secret exposure | New credential verified; old access revoked according to plan |
| TA10 | Security finding has many duplicate reports | R | Deduplicate by affected asset and root cause, preserve evidence, prioritize severity and exposure | Remediation owner and verification outcome clear |
| TA11 | Background job repeatedly fails on one record | N | Isolate failed work, surface reason and allow authorized scoped replay rather than replay everything | Healthy operations continue; repaired item processed once |
| TA12 | Tech Admin receives request to change a financial record | R | Require department business authorization and controlled correction evidence, no arbitrary DB edits | Audit identifies requester, approval, correction and reconciliation; no role bypass |

## Puksaan
No extra dashboards solely for numbers. No automatic investment or spend approval from AI recommendations. No production destructive action, arbitrary finance edits or raw secret display. Operational alerts are actionable; historical metrics available on demand. Explicitly distinguish business decision from technical action. Open policy P10/P12/P13 and provider capabilities affect implementation.
