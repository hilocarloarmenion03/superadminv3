# Anime signed transport worker
2026-12-12 | Core circulation | I02/I04/I06/P10

## Live implementation
- Anime main commits: 697e6c6 (outbound worker), 9c1f6cc (transaction-control correction), e6af1b9 (search-path/transaction-control clarification), 3dabf09 (rollback worker regression).
- Anime migrations: 20261212030400 worker, 20261212030500 procedure search-path attempt, 20261212030600 reset procedure SET clause. The worker pins search_path with pg_catalog.set_config as its first statement because PostgreSQL forbids COMMIT in a procedure that carries a SET clause.
- HQ main implemented all-peer worker support in 20261212034000_hq_all_peer_signed_transport.sql; HQ worker configuration is enabled for Anime, Manga and Merchandise, preserving department peer identities.
- Anime and HQ peer keys are enabled with the exact Anime authority allowlists. Anime worker configuration is enabled using the HQ publishable API key only (no service-role or secret key).
- Anime cron runs every minute. After correcting the transaction-control issue, the worker completed an actual signed HTTPS Anime→HQ ping: Anime outbox job done/accepted, HQ receipt accepted, worker_attempt outcome done.
- HQ all-peer cron completed an actual signed HTTPS HQ→Anime ping: HQ outbox job done/accepted, Anime receipt accepted, worker_attempt outcome done.
- Both cron schedules are active and recent calls succeeded. No actual acquisition, grant, terminal, refund or settlement business message has been sent.

## Verification evidence
- Rollback-only packet-preparation test passes and is tracked at database/tests/anime_transport_worker.sql.
- Live database verified HTTP 1.6 and pg_cron 1.6.4, private HTTP schema, exact enabled peer keys/capabilities, enabled worker configuration, signed ping receipts in both directions, and successful cron execution.
- A first Anime worker cron attempt failed because the procedure carried a SET search_path clause while using COMMIT. The clause was removed; the procedure sets its path as its first statement instead. A subsequent scheduled execution completed successfully and both signed pings were accepted.
- The Supabase advisor still flags the procedure's mutable search_path because it does not understand the first-statement set_config pattern; the procedure is private, cron-only, fully schema-qualified, and documents this transaction-control constraint.
- No persistent business test records, supplier intents, approvals, budget holds, grants, subscription payments, refunds or payouts were created.

## Remaining business acceptance
1. Use an actual negotiated Anime supplier quotation, verified rights evidence and a real HQ-approved budget to execute one signed acquisition intent → HQ receipt → Executive decision/grant → Anime bind → HQ terminal acknowledgment. Do not fabricate the underlying commercial data.
2. Complete concurrent budget exposure, late grant, cancellation/no-grant, lost-ACK and retry acceptance.
3. Complete real media-byte/container/codec inspection and authenticated supplier/subscriber browser acceptance.
4. Finish HQ-integrated Anime refund, termination and independent-review workflows. Anime currently has one active Administrator; do not invent a second reviewer.
5. Configure actual subscription terms/payment provider and supplier settlement only with owner-approved prices, terms and provider evidence.

## Regression and business-boundary follow-up
- Re-ran 27 tracked Anime SQL regression files against the live Anime database after peer activation and worker installation: 26 passed. The standalone anime_supplier_compensation.sql call was blocked by the connector safety check; anime_supplier_full_acceptance.sql passed.
- Fixed stale rollback-test assumptions that treated the HQ peer as ping-only after its authority capabilities were enabled. Tests now restore postgres role explicitly before private peer-key fixture mutations, and no longer assert that a live authority capability is unavailable.
- The termination-stale regression now asserts fail-closed behavior when the HQ Anime termination receiver/capability is absent; it passes. HQ issues #2 (Anime refund authority) and #3 (Anime termination authority) remain open.
- Live Anime business tables were verified empty: no inquiries, acquisition intents, commitments, deliveries, catalog works/episodes, subscriber periods, supplier obligations/settlements, support cases, refund proposals or terminations. Only signed ping transport receipts/jobs persist.
- No commercial data, prices, rights evidence, budget, grant, payment or settlement was fabricated.
