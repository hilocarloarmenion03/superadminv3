# Merchandise permanent shortfall remedy checkpoint

**Date:** 2026-12-12 Asia/Manila  
**Department:** Merchandise V3  
**Scope:** Core customer remedy only; no cross-system authority grant or real financial effect.

## Implemented

1. Buyer can request an exact same-SKU replacement for the full frozen missing quantity when the current order's replacement terms are present.
2. Administrator reviews the request and can offer only the exact requested quantity after providing policy evidence and verifying available, unheld stock.
3. Buyer explicitly accepts the offer. Existing replacement lifecycle then performs stock allocation, pick, pack, dispatch and cumulative delivery receipt.
4. A pending or delivered replacement blocks a conflicting shortfall refund. If the buyer declines or the Administrator cancels the request before dispatch, the refund path remains available.
5. Permanent shortfall completion requires each missing line to have either an exact confirmed refund or a fully delivered replacement with exact receipt quantity.
6. A delivered shortfall replacement keeps the customer case open for buyer acknowledgement; the buyer resolves it after the physical remedy is complete.
7. The shortfall terminal event records the replacement ID and delivered quantity. Replacement consumes inventory and cost pool through a separate movement; it creates no new payment or sale event.
8. Shipping policy reviews now carry immutable revision and supersession links. A zero-refund assessment can be corrected; a declined/withdrawn proposal can be superseded. Active or confirmed refunds cannot be overwritten, and completion reads only the latest review.

## Regression evidence

- \`supabase/tests/shortfall_replacement.sql\`: passed. Covers buyer/Admin authorization separation, exact quantity, request/offer replay, buyer visibility of offer evidence, conflict denial against a refund, acceptance, inventory allocation, dispatch, receipt, exact shortfall closure, buyer acknowledgement, stock/cost conservation and no duplicate payment/refund/sale.
- \`shortfall_shipping.sql\`, \`permanent_shortfall.sql\`, \`partial_delivery_discrepancy.sql\`, \`return_replacement.sql\`, \`core_after_sales_cycle.sql\`, \`failed_delivery_attempts.sql\`: passed after the new migrations.
- Twenty-two focused Merchandise rollback suites passed across shortfall/after-sales, supplier compensation/settlement, inventory/quarantine, and replenishment.
- All test SQL uses rollback transactions. Post-test production counts are zero for orders, cases, replacements, shortfalls, shipping reviews, refund proposals, refund operations, stock movements and money events.

## Not yet accepted

- Vercel production build for source commit \`07d10e1\` was BUILDING at the time of this checkpoint. The previous READY deployment predates the new buyer/Admin UI.
- Vercel SSO protection is enabled; protected authenticated browser testing was not performed.
- No genuine signed Merchandise → HQ procurement intent/grant/bind/terminal business exchange was performed. Transport ping receipts are not business acceptance.
- Supplier contract amendments remain blocked on a documented HQ exposure transition for superseding an already-bound commitment.
- No new paid service, unapproved commercial terms, real payments, external payouts, or fabricated business records were introduced.
