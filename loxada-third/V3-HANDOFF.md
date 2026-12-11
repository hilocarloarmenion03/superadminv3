# V3 foundation handoff — 2026-12-11

This directory in `hilocarloarmenion03/superadminv3` on `main` is now the central planning reference for all four V3 systems. It contains an exact copy of all 108 files under `loxada-third/` from the original planning repository at commit `eb58922c2d0ad96f2ceabd4e81087e6a022d46cb`. The original source directory remains intact as a historical reference. Relative links within the copied documents are preserved. Read [navigation.md](navigation.md), [diary.md](diary.md), [architecture-puksaan/decisions.md](architecture-puksaan/decisions.md) and this handoff together. Older checkpoint wording is historical; this handoff supersedes the previous deployment status and the location of future documentation updates.

## Four clean foundations
| System | Repository | Clean main commit | New database |
|---|---|---|---|
| Headquarters | [superadminv3](https://github.com/hilocarloarmenion03/superadminv3) | 1865a951cf3d4947a7b8d1cf92587e3a84402a76 (before documentation copy) | superadminv3DB |
| MangaLightNovel | [mangalightnovelv3](https://github.com/lozadatech01/mangalightnovelv3) | a9e369597d1505020037aa0e9a126c6975df3c16 | mangalightnovelv3DB |
| Anime | [animev3](https://github.com/hebratech01/animev3) | da3d494afa08bafc5dc4dd0eb790f947db46edb1 | animev3DB |
| Merchandise | [merchv3](https://github.com/padregandatech01/merchv3) | ea0550ae4a85370c4d7feb02c42f6e4c3e2c27b8 | merchv3DB |

All four new databases were observed healthy in Singapore (ap-southeast-1), PostgreSQL 17.12.0.002, in the respective preparation passes. Each starter was reduced from 54 to 14 foundation files; no legacy application code or business data imported. Documentation-only SQL/Python samples are illustrative verification/architecture material, not migrations or deployed business code. No business features or database writes in cleanup. The previous production systems remain untouched. Build status must be verified for each new release; runtime/database binding, dependency pinning and actual auth/role tests remain pending.

## Controlling next move
User directed independent clean-room implementation, zero incremental cloud/software cost, and four new projects. Prior monorepo/single-transactional-database assumptions must now be reconciled with actual four separate repositories, four separate PostgreSQL projects and independent auth realms. Before schema implementation, resolve data ownership and cross-database contracts: departmental transactions local, headquarters authority via durable scoped delegation or recoverable holds, authenticated versioned source events, per-source outbox/inbox receipts and reconciliation, headquarters warehouse with governed analytical scopes. No distributed atomicity assumption, no cross-department identity merge, no privileged universal credentials, no speculative paid services. Update the architecture and implementation sequence explicitly rather than silently applying single-database assumptions. Keep all established requirements, no ordinary UI notes, genuine BI, and final three-year authentic data population after verified implementation.

Future diary/navigation/architecture updates belong in this new repository. Do not edit both copies as parallel sources of truth.

## Integration adjustment completed
[Four-System Integration Architecture v1.0](integration-architecture/README.md) now controls the four-repository/four-database implementation. Initial executable contract only; next actual implementation gates IX01–02, then HQ and ETL/BI in same vertical slice. No further broad planning.
