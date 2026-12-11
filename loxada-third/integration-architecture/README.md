# Four-System Integration Architecture v1.0
2026-12-11 | Controlling V3 topology adjustment. Supersedes single-database/monorepo assumptions in AP01/AP10/AP22, S01/S09/S13, physical, backend, frontend and infrastructure examples. All existing business policies, 14 roles, no notes U01, AD16 final three-year authentic data and hard-zero cost remain. No old application code reuse. The four new repositories and four separate Singapore databases are now the implementation targets.
- [boundaries.md](boundaries.md): ownership, identity, secure integration, warehouse and runtime topology.
- [protocols.md](protocols.md): cross-DB authority, exceptional financial approval, source delivery, reconciliation, analytics and failure handling.
- [implementation.md](implementation.md): ordered executable vertical slice, acceptance gates and scope.
- [Initial executable contract](../../contracts/integration-v1.mjs): dependency-free structural reference for the first Merchandise source events, not an authenticated endpoint, database schema or production API.

No further broad planning phase. Begin actual clean-room implementation next: verify exact environment and dependencies, create isolated schema/identity and a complete Merchandise -> HQ DW/BI vertical slice, then expand the remaining roles. Initial contract code is the only runtime-independent foundation implemented in this adjustment. No production/legacy changes, database writes, billing changes, credentials or network integration provisioned.
