# Merchandise–Headquarters acceptance corrections checkpoint
2026-12-12 Asia/Manila | IX02–IX06 remain open; no final release acceptance.

## Current Merchandise implementation

**Source:** \`padregandatech01/merchv3\` main \`07d10e127af0faf4e609033ef0fb5e93900e5b09\`.

- The local supplier and inventory cycle covers quotation/revision, procurement, HQ-authorized commitment, advance/credit, receiving/inspection, accepted stock, payable, invoice, settlement, supplier completion, and replenishment decision lineage.
- The customer cycle covers catalog/offer, cart/checkout, payment, pick/pack/dispatch, delivery observation, partial delivery and permanent shortfall, return/inspection/disposition, refund proposal and independent assessment, replacement, and customer-case resolution.
- **Missing-delivery replacement is now supported** through the existing replacement lifecycle: buyer requests the exact same SKU and full frozen missing quantity under the current order's replacement terms; Administrator offers only after checking the current policy evidence and available stock; buyer accepts; stock is allocated, picked, packed and dispatched; receipt is recorded cumulatively. Shortfall completion accepts either an exact confirmed refund or a fully received replacement. The replacement does not create a new charge or sale event.
- **Shipping policy reviews are revisioned and append-only.** A zero-refund assessment can be corrected; a declined/withdrawn positive proposal can be superseded by a new review. An active or confirmed refund cannot be overwritten. Completion evaluates only the latest review, preventing an older zero decision from masking a newer unresolved proposal.
- The shortfall event carries the replacement ID and delivered quantity. The customer case moves to buyer acknowledgement after a replacement is delivered; refund-only shortfall closure remains automatic when all other policy gates pass.
- Twenty-two focused Merchandise rollback suites passed across permanent shortfall, shipping review, partial delivery, returns/replacements, after-sales, supplier contract/settlement, inventory, quarantine, and replenishment. The new \`shortfall_replacement.sql\` regression verifies buyer/admin separation, replay, stock and cost conservation, no duplicate payment/refund/sale, terminal receipt, shortfall closure and buyer acknowledgement.
- Post-test production checks found zero retained orders, customer cases, replacements, shortfalls, shipping reviews, refund proposals, refund operations, stock movements or money events. Product/SKU/stock/cost-pool fixtures also remain empty. Tests use rollback transactions only; no real payment, supplier payout or durable classroom order was generated.

## Merchandise–HQ authority and transport

- Both Merchandise and HQ signed transport workers remain enabled and scheduled. Each direction has two completed ping jobs and two accepted signed ping receipts. This proves authenticated ping transport only.
- Merchandise and HQ signed-transport and HQ authority regression suites pass. HQ procurement intent/hold/terminal projections still contain zero Merchandise records; Merchandise has no durable procurement intent or commitment from this QA.
- No actual signed procurement intent → HQ grant → local bind → HQ terminal reconciliation has been executed. No budget hold or supplier commitment was created during this work.
- The buyer and supplier sandbox configuration currently has classroom/sandbox flags enabled, but all test business transactions were rolled back and no real payment provider was called. Do not describe the sandbox flags as disabled.

## Deployment and acceptance status

- A production deployment was started for source commit \`07d10e1\` in the Merchandise Vercel project; it was still BUILDING at the time of this checkpoint. The prior READY production deployment was on an older commit and did not include the new shortfall UI.
- The Merchandise Vercel project has SSO protection enabled for production and preview deployment URLs. No authenticated browser acceptance was performed in this checkpoint.
- This work changes only Merchandise and its central HQ documentation. It does not claim Anime, MangaLightNovel, or four-system completion.

## Remaining core acceptance

1. Verify the new production build becomes READY, then run protected authenticated browser acceptance for buyer request, Administrator offer, buyer acceptance, inventory allocation, dispatch, receipt and buyer case acknowledgement.
2. Complete a controlled real signed Merchandise–HQ business authority round-trip only when there is an exact owner-approved supplier quote and approved budget scope. Do not create synthetic intent/hold records to make the test appear complete.
3. Resolve the documented supplier contract-amendment authority transition. The exact HQ exposure treatment for superseding an already-bound commitment must be defined; do not invent tolerance or budget rules.
4. Finish remaining customer/fulfillment exception variants, provider recovery and bounded operational retries, then concurrency/security/restore acceptance.
5. Only after core business and cross-system acceptance, finish warehouse source reconciliation, enterprise DW/ETL/OLAP and BI. Historical three-year population remains last.

No new paid services, commercial terms, real financial effects, or fabricated business history were introduced.
