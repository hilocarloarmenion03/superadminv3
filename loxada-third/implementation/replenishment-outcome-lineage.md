# Merchandise — replenishment decision-to-outcome lineage

**Date:** 2026-12-12  
**Status:** Local replenishment lifecycle lineage implemented and rollback-verified. Real authenticated Merchandise–Headquarters and browser acceptance remain open.

## Documentation alignment

This checkpoint implements the existing nonbinding replenishment decision and human-authority requirements. It does not create a new commercial policy, purchase authority, budget rule, or supplier term. It follows the Merchandise-first implementation boundary and preserves the existing HQ-owned authority contract.

Relevant scope: FR-ME01, FR-PH06, FR-BI23; P06/P08/P10; CMD32 and existing supplier procurement commands; I04/I05/I14/I17/I19/I20/I24; IX02–IX06.

## Implemented

- Added the private, read-only replenishment_outcome(uuid) projection and extended the Administrator-only merch_analytics_inputs() result with a per-decision outcome.
- A same-quantity accepted decision remains attached to the exact quote selected in the recommendation. Its projection follows the quote's existing intent_id, procurement intent, bound commitment, accepted receipts, supplier payable, invoice, settlement/advance/credit allocation, and supplier completion record.
- A changed-quantity decision is deliberately different: the decision creates only its quote-revision request. The exact supplier response is identified by the child quote's revision_event_id matching that decision's request ID. The first decision stops at awaiting_supplier_revision or revision_submitted_for_review; it cannot inherit a later quote's procurement. A fresh analysis and separate human decision are required before authority.
- The normal same-quantity path reports pending supplier response, Headquarters authority request/grant, supplier acceptance, binding, supply outstanding, financial outstanding, unresolved concern, completion-record pending, and completed/released/expired/declined states.
- The projection reads the existing immutable business records. It creates no purchase request, authority hold, commitment, receipt, payable, invoice, settlement, advance, credit, or completion record.
- Minor-unit monetary amounts cross the JSON boundary as decimal strings. The helper has no direct execute grant to anon, authenticated, or service_role; the existing Administrator workspace boundary remains the only application entry point.
- The Administrator's replenishment-decision panel now displays the exact current quotation, authority state, binding commitment, accepted and outstanding quantities, pending inspection/quarantine, payable, open payable, residual cash paid, applied advance/credit, and completion record when those facts exist.

## Verification

- Applied database migration 20261212021536_merch_replenishment_outcome_lineage to the Merchandise V3 Supabase project. The tracked migration is supabase/migrations/20261212021536_merch_replenishment_outcome_lineage.sql.
- Extended supabase/tests/replenishment_decision_cycle.sql. The rollback test passed through exact quote revision, a separate fresh decision, authority request and synthetic classroom grant, supplier acceptance, binding, delivery, accepted receipt, payable, invoice, classroom settlement, completion record, replay, access control, and the no-automatic-purchase boundary. It also proves the earlier revision-request decision does not inherit the later commitment.
- Twenty related rollback suites passed: replenishment_decision_cycle, core_business_cycle, core_after_sales_cycle, mixed_supplier_inspection, supplier_quarantine_reinspection, supplier_advance_allocation, supplier_advance_recovery, supplier_credit_application, supplier_completion_projection, supplier_completion_record, supplier_termination, supplier_termination_exceptions, supplier_linked_replacement, count_loss_recovery, failed_delivery_attempts, partial_delivery_discrepancy, replenishment_options, forecast_evaluation, signed_analytics_request, and supplier_performance_scope.
- The partial_delivery_discrepancy and source_evidence_audit fixtures were aligned with the already-required reviewed product specification and measurement gate; the partial-delivery suite and the safe product-readiness fixture segment passed. The full source_evidence_audit.sql script was not rerun because the SQL execution guard blocked the combined script containing refund-proposal operations; the full core after-sales suite passed independently.
- Post-test database inspection showed zero retained replenishment reviews, quote events, supplier quotes, procurement intents, commitments, receipts, payables, invoices, settlements, completion records, or rollback product/media/specification fixtures. The private helper remains non-executable by anon, authenticated, and service_role; the public analytics function remains authenticated-only and role-guarded.
- Vercel production deployment dpl_4mBRfEY8VD1v8epsd7tcmz3Rec9y is READY at application commit e0361adb1bef9a08b7c3bd4a56acfdce7b568ff2. Later Merchandise commits only aligned migration naming and test fixtures; no further runtime source change was made. A READY deployment is not authenticated browser acceptance.
- The authority grant and classroom settlement in the SQL regression were synthetic and transaction-rolled-back. No real provider, bank, budget, or supplier payment was used.

## Remaining core acceptance and next step

1. Complete genuine authenticated Merchandise–Headquarters signed authority acceptance for request, grant, exact binding, and terminal binding/release reconciliation against the current HQ implementation. Under I02, an ungranted request remains pending; do not invent a separate decline/no-grant action for Merchandise. The rollback suite's local synthetic grant is not proof of the signed cross-system business path.
2. Complete authenticated browser acceptance for Administrator, supplier, and buyer paths, including guest/reviewer boundaries and the latest deployed interface.
3. Close any remaining documented contract-amendment and customer-remedy exceptions before declaring the Merchandise core cycle complete.
4. Only after core acceptance, resume the documented enterprise DW/ETL, OLAP, four analytics, and historical-data work.

No real financial effect, historical data population, policy change, or additional spend was introduced.


## Additional Headquarters transport and authority verification — 2026-12-12

- Both production database transport workers are enabled and scheduled: Merchandise has an active signed-transport cron, and Headquarters has an active Merchandise signed-transport cron. Each side has an enabled worker configuration, publishable key present, and two enabled peer-key directions with Vault secrets present.
- Each direction has two completed ping jobs and two accepted signed ping receipts. This proves that the configured authenticated transport can reach the peer and complete harmless ping exchanges; it does not prove a procurement authority message was exchanged.
- The Merchandise and Headquarters signed_transport SQL suites passed. Headquarters authority_core, executive_procurement_workspace, merch_termination_authority, standing_procurement, merch_linked_replacement, and merch_termination_exposure_exceptions suites also passed.
- Headquarters' procurement-intent/authority-hold/terminal projection currently has zero Merchandise records. Merchandise has zero procurement intents and commitments. No live authority request, grant, hold, or terminal event was created for this QA.
- The current HQ authority policy (I02) requires an authenticated one-use grant before binding and keeps an ungranted request pending. No separate Merchandise decline/no-grant operation was added because the documented policy does not require one. A terminal release applies to an already granted but never-bound commitment.
- The Vercel 402 returned during an attempted HQ deployment was a no-op; no deployment was created. The HQ workspace repair was database-only and already applied/tested, so no Vercel deploy was required.
