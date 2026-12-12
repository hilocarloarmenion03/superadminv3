# Anime signed transport worker
2026-12-12 | Core circulation | I02/I04/I06/P10

## Gap found from live audit
Anime had a signed envelope, peer-key tables and typed acquisition handlers but lacked an outbound HTTPS worker and scheduler. HQ's existing worker remained scoped to Merchandise. A separate Anime migration has since activated the exact Anime authority peer allowlists in both directions.

## Implemented in Anime
- Commit 697e6c6 adds a private pgsql-http client schema, pg_cron scheduler, private worker configuration/attempt tables, peer-scoped packet preparation and outbound worker procedure.
- Commit 9c1f6cc pins the worker procedure search_path after the security advisor identified a mutable-path warning.
- Migration 20261212034000_anime_activate_hq_authority_peer is now on main and applied: Anime send allows anime.authority.intent, anime.authority.terminal and anime.authority.cancel; Anime receive allows anime.authority.grant and anime.authority.no_grant. HQ peer keys are active in the reciprocal direction.
- The one-minute Anime cron schedule is active and its first recorded run succeeded. The worker has no enabled peer configuration, zero attempts and zero non-ping jobs. It therefore exits safely without sending requests.
- No service-role key, budget, supplier request, payment, grant or real commercial action was created. The worker uses only the existing publishable-key boundary and signed envelope.
- HQ's current scheduled worker remains Merchandise-targeted. HQ issue #1 remains open; a reciprocal Anime-targeted HQ worker/configuration is still required before grant and terminal responses can be delivered automatically.

## Verification
- Rollback-only packet-preparation regression passed exact classroom sender/audience, operation, HMAC shape, durable attempt and lease transition.
- Live DB verified http 1.6, pg_cron 1.6.4, private HTTP schema ACL, one active cron schedule, pinned procedure search_path, zero enabled worker configs, zero worker attempts and zero non-ping jobs.
- Cron history records a successful CALL with no external request because configuration is disabled.
- Current Vercel production latest observed READY commit 1ad564d. Worker changes are database/migration-only; deployment of commits 697e6c6 and 9c1f6cc has not been observed and no frontend change is included in them.

## Remaining acceptance
1. HQ adds its Anime-targeted outbound worker and private publishable-key configuration, preserving the Merchandise worker.
2. Complete a signed HTTPS acquisition intent → HQ receipt → Executive budget decision → signed grant/no-grant → Anime binding/never-bound → HQ terminal round-trip.
3. Run real concurrent exposure and lost-ACK/retry acceptance, then complete authenticated browser and real media bytes acceptance.
4. Resolve HQ exceptional refund/reviewer and termination dependencies. Do not fabricate an independent reviewer, commercial budget, subscription price, rights evidence or supplier terms.
