# Scenario lab — Enterprise handoffs and shared behavior
2026-12-11 | BPO refinement v0.2 | Conceptual simulations, not production QA.
Cross-role cases supplement the four departmental scenario files. E=existing BPO, R=refinement, N=new candidate relative to planning baseline. A scenario can justify more than one optimization, and an optimization can serve several scenarios.

| ID | Scenario / participating roles | Coverage | Optimized behavior | Acceptance condition |
|---|---|---|---|---|
| X01 | Executive sees manga popularity and commissions adaptation: HQ-EX, ML-AD, AN-AD, AN-PC | E | Trace BI evidence -> initiative -> verified source rights -> assessed quote -> authorization -> order -> finished delivery -> distribution -> investment evaluation | End-to-end trace, no internal studio management |
| X02 | Same work inspires anime and merchandise simultaneously: HQ-EX, ML-AD, AN-AD, ME-AD | R | Reuse source identity/evidence, independently assess adaptation and manufacturing rights, budgets and commitments | One source reference, separate rights/orders/outcomes |
| X03 | Rights holder refuses adaptation permission | R | Close or revise initiative before unconditional commitment; retain findings and legitimate preliminary expenses | No unauthorized contractor order; clear outcome |
| X04 | Department proposes acquisition below delegated limit | R | Check remaining authority and material conditions; proceed without HQ manual approval only if authorized | No redundant approvals; commitments still traceable |
| X05 | Proposal approval expires before supplier accepts | R | Revalidate authority and terms; renew only if required | Expired approval cannot authorize new obligation |
| X06 | Invited supplier accepted invitation on different device | R | Secure identity/eligibility verification, scoped invitation, single acceptance and activation | No duplicate account or cross-department authority |
| X07 | Existing consumer also applies as Author | N | Preserve distinct role responsibilities and authorized context; avoid needless re-entry where policy allows; never infer supplier approval from consumer status | Identity and commercial obligations remain attributable, permissions isolated |
| X08 | Supplier suspended with active contracts | R | Restrict relevant access/action, preserve delivery/payment obligations; authorized alternate resolution | Suspension does not erase commercial commitments |
| X09 | Supplier talks to Admin in general chat then agreement | E | Reference discussion and structured negotiated terms; preserve accepted version | Chat alone not formal commitment; accepted scope usable in delivery |
| X10 | Admin receives duplicate title from different suppliers | N | Resolve canonical work/product identity without collapsing distinct rights, supplier offers or commercial versions | No duplicate public entry solely from source; provenance preserved |
| X11 | Customer charge confirmed but webhook missed | E | Reconcile provider status using authoritative reference; safely fulfill once | Payment/entitlement/order balances agree |
| X12 | Refund requested while provider state uncertain | E | Hold uncertain transaction for reconciliation, assess exceptional case, execute only authorized resolution | No double refund or assumed charge failure |
| X13 | Staff reviewer also submitted exceptional request | E | Require independent reviewer and applicable HQ authority; if unavailable escalate, do not self-approve | No prohibited self-approval; case retains history |
| X14 | Carrier outage impacts many deliveries | R | Group common incident, retain individual shipment obligations, restore updates and reconcile | No falsely delivered shipments; targeted recovery |
| X15 | A department BI feed is delayed or resends events | R | Freshness and coverage indicators, reconcile stable event identity, avoid duplicate aggregates | HQ report distinguishes missing from zero and avoids double counting |
| X16 | User seeks private data outside role or department | E | Enforce actual authority at every action and query; minimize cross-department exposure | No unauthorized data, including via export/search/BI |
| X17 | Supplier switches between agreement and delivery views mid-upload | R | Preserve scoped draft and upload state; confirmation for destructive changes | Work retained; no submission to wrong agreement |
| X18 | Multiple staff edit one proposal at once | N | Detect conflicting changes and preserve accepted revision history; require review of material differences | No silently overwritten terms or unauthorized accepted version |
| X19 | External system responds late or out of sequence | R | Preserve event identity/time, reconcile authoritative state, controlled retry/backpressure and scoped recovery | No state regression, duplicate fulfillment or runaway retry |
| X20 | Contract/order ends but unresolved payment or goods remain | R | Explicit outstanding obligation check; close operational portion only when appropriate; keep open financial or dispute case | No disappearing obligation; closure reflects actual outcome |

## Cross-cutting design constraints
- Common mechanism is not a requirement for identical pages, one shared physical database or new cross-department customer identity. Preserve account separation unless an approved policy changes it.
- Data freshness and completeness must be explicit for analytical decisions. Reporting dimensions and measures must use documented definitions and periods.
- Physical receipt, delivery, acceptance, payment and settlement each reflect their own actual evidence.
- Exceptions should be prioritized by actionable responsibility and grouped by root cause where appropriate. Preserve individual obligations.
- No forced new approval for ordinary standing-authorized action; no automated bypass of financial, rights or security controls.
- Policy-dependent cases remain conditional. No production execution, real payments, data or schema changes performed.
