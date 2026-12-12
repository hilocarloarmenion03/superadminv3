# HQ Executive procurement workspace regression repair
2026-12-12 | FR-HQ03 / P10 / CMD34 / Merchandise–HQ

## Defect
The authenticated Executive procurement workspace failed before rendering its data. The termination-request aggregate ordered by `x.received_at`, but the inner projection omitted that field. After repairing it, the same regression exposed a second omitted sort field: `x.approved_at` in the standing-policy aggregate.

## Implementation
- `20261212021259_hq_fix_termination_workspace_received_at.sql` restores `received_at` to the termination-request projection.
- `20261212021314_hq_fix_standing_policy_workspace_projection.sql` restores `approved_at` (and the existing scope hash) to the standing-policy projection.
- Both migrations use definition-hash guards to reject concurrent changes and preserve the Executive-only function boundary.
- The existing workspace UI and command contracts remain unchanged.

## Acceptance
The rollback-only `supabase/tests/executive_procurement_workspace.sql` now explicitly checks all four workspace collections and verifies the existing Executive-only budget, exact hold replay, exposure and grant-queue path. It passed against the hosted `superadminv3DB` project after both migrations. The test uses simulated authenticated SQL session claims backed by existing sessions; this is not browser sign-in or signed peer acceptance. Fixtures roll back.

No commercial records, budgets, commitments, refunds, supplier terms or peer configuration were retained or changed. No frontend deployment or browser acceptance was claimed. No paid service or additional spend.
