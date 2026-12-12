# Anime signed transport worker
2026-12-12 | Core circulation | I02/I04/I06/P10

## Gap found from live audit
Anime's signed envelope, peer keys, receive dispatch and durable outbox existed, but the deployed Anime database had no HTTP extension, no pg_cron scheduler, and no outbound worker. HQ's existing worker was scoped to Merchandise. Both Anime↔HQ peer keys were enabled for ping only; therefore Anime commercial jobs could not circulate.

## Implemented in Anime
- Added a private pgsql-http client schema and pg_cron scheduler; did not enable pg_net.
- Added a disabled-by-default worker peer configuration for the single HQ classroom peer, private worker attempt telemetry, a peer-scoped packet preparer, and an outbound worker procedure.
- Worker commits the signed attempt before HTTPS, uses the existing classroom publishable-key boundary, validates response size and signature through the existing finish command, retries by durable lease and bounded attempts, and quarantines exhausted work for review.
- One-minute cron schedule is installed but inert until the owner-authorized HQ publishable key is configured and the peer capabilities are mutually enabled. No API key, Vault secret, budget, supplier request, payment, or capability was activated by this migration.
- No changes to HQ or other department namespaces. HQ counterpart worker expansion remains a coordinated dependency; the current HQ worker is still Merchandise-targeted.

## Verification
- Migration is tracked in supabase/migrations/20261212030400_anime_signed_transport_worker.sql.
- Rollback-only packet-preparation regression validates exact classroom sender/audience, ping operation, HMAC envelope, durable attempt and lease transition.
- Live post-migration checks: extension installation, private schema ACL, cron job registration, worker config disabled/no configured peer, and zero non-ping Anime authority jobs.
- This proves Anime worker readiness and safe fail-closed behavior, not live signed Anime business transport or a complete business cycle.

## Remaining acceptance
HQ must add an Anime-targeted worker path and reciprocal capability allowlists. Then configure the existing publishable key and owner-approved classroom capability keys, send a genuine authorized acquisition intent through HQ Executive budget control, verify grant/terminal receipts, and complete authenticated browser and real media bytes acceptance. No real commercial action or price is assumed.
