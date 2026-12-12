# Four-system circulation — operational checkpoint
2026-12-12

## Purpose
This checkpoint records the work required to make the four Loxada V3 systems communicate continuously and preserve their own business authority: Headquarters, MangaLightNovel, Anime, and Merchandise. It distinguishes transport health, regression evidence, production deployment, and real business acceptance.

## System identities and continuous transport
| System | Namespace | Scheduled worker | HQ peer |
|---|---|---|---|
| Headquarters | `hq-v3-classroom` | Active; dispatches to all three departments | Anime, MangaLightNovel, Merchandise enabled |
| MangaLightNovel | `manga-v3-classroom` | Active; new cron worker every minute | `hq-v3-classroom` |
| Anime | `anime-v3-classroom` | Active; cron worker every minute | `hq-v3-classroom` |
| Merchandise | `merch-v3-classroom` | Active; cron worker every minute | `hq-v3-classroom` |

MangaLightNovel now has its own private HTTP extension schema, signed outbox worker, attempt telemetry, HQ publishable-key configuration, and one-minute cron schedule. The worker uses the same signed request/receipt protocol and current operation allow-list as the other systems. The HQ worker already has Manga enabled in both directions.

### Actual network smoke evidence
- HQ → Anime: 3 successful ping jobs.
- HQ → MangaLightNovel: 2 successful ping jobs.
- HQ → Merchandise: 3 successful ping jobs.
- Anime → HQ: 3 successful ping jobs.
- MangaLightNovel → HQ: 2 successful ping jobs, including a new post-worker deployment smoke.
- Merchandise → HQ: 3 successful ping jobs.
- All recorded ping jobs are terminal `done`; worker attempt outcomes are successful. These are transport checks, not business transactions.

## Authenticated business authority paths
- Anime → HQ: acquisition authority, grant/no-grant, refund/exceptional assessment, and contract termination paths are represented in the department and HQ command boundaries.
- MangaLightNovel → HQ: exact Publisher quotation intent and evidence hash; HQ Executive budget reservation or no-grant; signed grant/no-grant response; department binding/release terminal; shared HQ budget exposure. HQ and department workspaces are committed.
- Merchandise → HQ: procurement/authority and signed warehouse event/analytics paths are represented in the existing department/HQ implementations.
- HQ Executive budget exposure includes the Manga peer and is exercised by rollback regression. Technical Administrator is not permitted to create Executive budgets.

## Regression evidence
All fixtures below are rollback-only; no synthetic orders, payments, commitments, quotes, or inventory are retained.

| System | Tests passed |
|---|---:|
| Headquarters | 11 database regression tests |
| Anime | 28 database regression tests |
| MangaLightNovel | 10 database regression tests, including Publisher→HQ authority and signed transport |
| Merchandise | 66 tests: 59 `supabase/tests` plus 7 `database/tests` |

The Merchandise catalog and retail/warehouse regression fixtures were aligned with current reviewed product, rights, media, customer terms, payment-operation, exact pick/pack, and fulfilled cost/event requirements. No application business policy was weakened to make tests pass.

The HQ all-peer signed transport regression was updated to assert Manga authority capabilities and the Merchandise peer projection; it passes. The HQ Manga authority regression verifies exact budget reservation, shared exposure, bound terminal reconciliation, no-grant delivery, replay safety, and Technical Administrator denial. Manga's Publisher authority regression verifies exact quotation revision, HQ grant binding, release/no-grant behavior, and replay handling.

## Production deployment state
- MangaLightNovel: latest observed production deployment `5a3ca99e` is READY; includes the scheduled signed worker migration. The Publisher/HQ workspace UI is also in a READY production ancestor.
- Anime: latest observed production deployment `b3269db0` is READY.
- Merchandise: latest observed production deployment `996d7fe1` is READY; subsequent changes are test-fixture-only.
- Headquarters: latest READY deployment `964ca455` remains active and includes the Manga Executive procurement navigation. A newer source build exposed two TypeScript BigInt-literal target errors in the Anime exceptional-authority UI. Both were corrected on main (`be6006c7`, `dbae6ba6`) using the supported BigInt constructor. The fixes have not yet been redeployed.

### Deployment blocker requiring user/platform action
Vercel rejected the fresh HQ deployment with HTTP 402, `api-deployments-free-per-day`, stating the deployment API quota is exhausted and to retry after 24 hours. No billing, plan, team, or security setting was changed. A local CLI fallback was unavailable in the execution environment (no Vercel CLI and no network access to clone the repository). The existing READY HQ deployment remains live; the latest corrected source is on GitHub main but awaits a fresh production deployment after quota reset or user-resolved Vercel capacity.

## What has not been represented as complete
- No real supplier or Publisher quotation, approved budget, commercial commitment, payment, or physical delivery was created. Real business records require actual counterparties, exact terms, and Executive-approved budgets; rollback fixtures are not substitutes.
- Ping success proves authenticated transport in both directions, not a full real commercial transaction from each department through HQ and back.
- Actual browser sign-in and cross-role UI acceptance were not performed for all 14 accounts in this session. The role and command boundaries were tested at the database level.
- The central BI/warehouse path has signed source packet regression, but a full real-period cross-system warehouse reconciliation was not claimed here.
- MangaLightNovel's HQ Publisher authority is implemented; the downstream content delivery, publication, Reader commerce, and Author acquisition lifecycles remain separate product-process scope and must not be inferred from the authority handshake alone.

## Next execution order
1. After Vercel quota reset or user-resolved capacity, deploy the corrected HQ main commit and verify the production build is READY.
2. Perform genuine authenticated browser acceptance across Executive, Technical Administrator, Manga Administrator/Publisher, Anime roles, and Merchandise roles; verify each role can only execute its own commands.
3. Use actual approved commercial evidence to execute one controlled end-to-end authority transaction per department, then verify signed receipt and HQ reconciliation; do not invent quotes or spend.
4. Verify actual Merchandise warehouse events and Anime/Manga authority outcomes appear in HQ with matching event IDs, effect keys, and source revisions.
5. Continue any remaining department-specific downstream processes only after the four-system circulation itself passes these acceptance gates.
