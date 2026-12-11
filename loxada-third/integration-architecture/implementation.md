# Implementation starts here — no further broad planning
2026-12-11 | V3 four-system topology. Clean-room only; use existing planning as requirements, no legacy code imports. All four app foundations already deployed. New business schema/data not yet created. Initial executable structural contract added in HQ; no HTTP routes or database writes yet.

| Gate | Actual implementation/proof |
|---|---|
| IX01 | Confirm four new refs, env binding/issuer, free plans/quotas and runtime regions without disclosing keys; ensure classroom gate, dependency pin/lockfile and supported Node runtime. Verify blank business schema, migrations target guard, no existing old DB writes. |
| IX02 | Build Merchandise scoped local auth/customer/staff/supplier account and current grant, actual supplier commitment and accepted receipt/stock, offer, order/reservation/obligation, verified sandbox payment and allocated money, dispatch/delivery and cancellation/refund. Complete real UI with correct labels, skeletons, automatic filters; nonowner roles and concurrency. |
| IX03 | Implement HQ exact intent authorization/hold and local use/tombstone, durable receipt and reconciliation; test two competing holds, lost confirmation, expired grant after prior commit, same key changed evidence, reviewer independence. |
| IX04 | Implement actual local outbox and HQ authenticated pull/inbox/staging, event type/schema validation and durable disposition; contract tests identical across repos. Test forged/wrong peer, signature tamper/replay, lost ACK, retry, conflicting payload, late commit and restore. |
| IX05 | Implement HQ warehouse migrations, real source-derived order, fulfillment, money/allocations and stock facts plus dimensions, ETL and SQL ROLAP; exact totals, date/price history, rank, slice/dice/pivot/drill/roll, coverage/revision and local Metabase connected read-only. Extend initial event subset as required, not three events as entire DW. |
| IX06 | Implement scoped department BI queries and HQ Executive/Tech dashboards, actual role/measure restrictions, missing feed and service recovery, performance and free quota measurement. |
| IX07 | Extend Manga/Anime and all 14 roles, all business workflows and provider/rights/financial controls, independent credentials, actual assets and role UI. Run prior AP/PV/BV/FV/IV/AC scenario gates and repair. |
| IX08 | Final three-year authentic data only after validated workflows; source causal history, real coherent accounts/records/assets, full SQL/OLAP/BI verification and final QA/academic presentation. |

Next coding session starts IX01 and IX02, with IX03–05 in the first complete integrated slice. Implement only necessary components and test actual transactions before expanding. No claim of complete system or database setup based on structural test. Numeric performance and availability targets remain provisional until measured. No paid resources. 
