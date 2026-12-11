# Loxada Third — Comprehensive frontend architecture v1.0
2026-12-11 | Design baseline, not implemented screens or verified runtime. Governing [SRS](../requirements/README.md), [domain model](../domain-model/README.md), [backend architecture](../backend-architecture/README.md), [data architecture](../data-architecture/README.md), [physical data](../physical-data/README.md), [academic scope](../academic-scope.md) and [U01/AD01–16](../physical-data/authenticity.md).
User priorities: actual page loading time, understandable naming, optimized workflow/UI/UX. Research precedes design. All four sites and 14 roles retain their legitimate business boundaries.

| File | Scope |
|---|---|
| [research.md](research.md) | 11 research-to-decision groups, public sources, framework and UX decisions |
| [performance.md](performance.md) | Core Web Vitals, proposed local timing/transfer targets, render/cache/navigation strategy, destination-matching skeletons |
| [navigation-naming.md](navigation-naming.md) | 14 role-specific navigation proposals, landing tasks, controlled naming and label tests |
| [workflows.md](workflows.md) | 12 interaction patterns, 14 role journeys, actual auto-fire filter semantics, forms and transaction recovery |
| [application.md](application.md) | Distinct four-site visual layout architecture, 18 component contracts, state/cache and accessibility rules |
| [bi-media.md](bi-media.md) | All five admin BI workspaces, actual OLAP operations, reader/player and asset requirements |
| [verification.md](verification.md) | 94 FR/24 NFR family-level mappings, 18 frontend test gates, element-by-element Puksaan |

## Binding architectural direction
- Measure actual useful content and end-to-end task completion, not just visual placeholder; Google's good p75 LCP <=2.5s, INP <=200ms, CLS <=0.1. Proposed local route, filter, input, media and analytical budgets require actual workload/device/provider validation. No measured score yet.
- Candidate hybrid server-first rendering with persistent role-specific shell, partial internal transitions, independently streamed actual destination, selective code/data prefetch and scoped caching. Next.js is a candidate, not final framework/version. Destination-specific skeleton MUST share layout geometry, content shape, role and responsive breakpoints with ready destination; no generic invented skeleton. No whole-page reload for ordinary internal task, filters or mutations; explicit legitimate scope/external redirect exceptions.
- Plain-language business terms; proposed labels tested using first-click and comprehension tasks. One primary workspace, contextual related views, no unrelated scrolling route stack. Distinct four department designs, shared accessible primitives, no universal dashboard. No gratuitous hero; primary task decides visual hierarchy. Optimized workflows reuse accepted data, reduce re-entry and navigation, preserve recovery context; no bypass of consent/authority.
- Correct immediate facet filtering, debounced text, scoped query generation, visible active filters and same eligible offer/SKU predicate; never local filter only a paginated subset. Exact price/variant/media and real availability. Safe operation key and revision, pending/unknown actual state, no optimistic money/stock/rights.
- All five Admin roles actual role-specific OLAP, four analytics types, ranking, evidence and decisions. No fake cube/metric, no consumer BI; no mandatory dashboard wall. Real media, actual thumbnails, reader and player with relevant continuity.
- WCAG 2.2 AA candidate, mobile/desktop responsive and keyboard/screen reader tests. U01 no developer/demo/academic notes in ordinary UI, legitimate actionable state and required notices remain. AD16 authentic coherent minimal test data earlier (2022 permissible), three-year final population after validation; fictional provenance separately documented and isolated from live effects. No actual data populated.

## Next
Infrastructure and deployment architecture: assess existing code/repo/runtime/provider capabilities, costs, budgets, isolated PostgreSQL setup, workers, object/media storage, CDN/cache, security and actual BI connector. Choose stack only after Puksaan. Cross-layer architecture review, complete isolated vertical retail DW/BI implementation with actual transaction/ETL/cube and task/performance tests; expand remaining roles and flows. Visual design/token finalization and component/screen implementation follow selected stack; run actual usability and accessibility tests. No production modification, Figma design, UI implementation or test execution in this phase. The existing 14 SQLite proof checks remain separate. No full scenario semantic audit or teacher-specific rubric verified.

## Infrastructure handoff
[Infrastructure architecture v1.0](../infrastructure/README.md) defines regional compute, CDN/media, cache/connection and release/test boundaries for actual performance. Existing databases in US East; Singapore candidate to measure. No actual performance or deployment proof yet.

## Cross-layer UI clarification v1.1
[Architecture Puksaan decisions](../architecture-puksaan/decisions.md) require derived actionable queue (To do candidate, test label), no duplicated task/record or separate page solely for entity; scope-aware classroom gate separate from business login, server data access without needless internal HTTP loopback. No changes to U01 or destination-specific loading. Actual usability tests pending.
