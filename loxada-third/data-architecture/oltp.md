# Logical OLTP relational architecture v1.0
2026-12-11 | design specification, not migration SQL. All four systems, 14 roles. Derived from E01–E65, L01–L30, I01–I25, SRS and P01–P13. Relations below are proposed normalized relation families (names are logical). Shared relations instantiated only in applicable owner scope, not replicated authoritative copies. Separate operational and analytical schemas; actual deployment topology TBD. Do not use generic polymorphic FK without enforcement: local typed links are FKs; cross-owner references have namespace, verified type/ID/version and reconciliation, not fictional cross-database FK.

Notation: id PK (stable opaque key); FK -> relation; UQ unique business key; v = immutable version; time = UTC instant with local business calendar where required. Every scoped relation inherits department/environment, creation and actual effective timestamps as relevant. Money integer minor units + ISO currency (PHP baseline); quantities exact integer base units for countable goods or validated decimal for actual agreed unit, never floating money; version intervals [from,to). Required columns non-null unless optional indicated. Sensitive operational data restricted; no authentication secrets in analytical evidence. Mutable current projections may be maintained transactionally, never overwrite accepted terms/history. Constraint notation describes logical enforcement; implementation DDL, exact nullability, indexes, deletes and transaction isolation follow review.

## Shared identity and commercial source
| Relation (PK unless indicated) | Core attributes and FKs | Constraints / source concept |
|---|---|---|
| account | id, dept, identity_ref, status, created_at, verified_at?, activated_at?, closed_at? | identity scoped; no cross-dept merge; E01 |
| role_grant | id, account_id FK, role_code, scope, granted_by, valid_from,to?, revoked_at? | role catalog fixed 14; current authorization at action; E02 |
| verified_contact | id, account_id FK, type, protected_value, verified_at, replaced_at? | unique verified login identity in applicable auth scope per provider design; E01,E04 |
| invitation | id, dept, role_code, intended_contact_ref, issued_by, issued_at, expires_at, outcome, accepted_account_id? FK, accepted_grant_id? FK | at most one accepted grant; D04 E03 |
| auth_challenge / session_ref | id, account_id? FK, invitation_id? FK, purpose, protected provider ref, expires_at, consumed/revoked_at?, scope | provider may own actual secrets/session; never duplicate password store without need; E04,E05 |
| counterparty | id, legal_identity_ref, display_name, type | actual person/org separate from login; E06 |
| supplier_relationship | id, counterparty_id FK, dept, supplier_role, eligibility_state, effective_from,to? | scoped active relationship; E06 |
| supplier_representative | relationship_id FK, account_id FK, grant_id FK, valid_from,to?; PK relationship/account/grant | explicit verified scope; E06 |
| eligibility_application | id, account_id FK, relationship_id? FK, submitted_at, status | E07 |
| eligibility_revision / decision | id, application_id FK, version, evidence_ref, outcome, reviewer_grant_id FK?, effective_at? | UQ application/version; decision bound to evidence; E07 |
| privacy_request | id, account_id FK, request_type, verified_at?, assigned_owner, outcome, closed_at?, restricted evidence ref | affected typed links; authorized retention/deletion; E08 |
| inquiry | id, relationship_id FK, subject_ref?, owner_grant_id FK, state | nonbinding; E09 |
| inquiry_message | id, inquiry_id FK, sender_account_id FK, body_ref, sent_at | contextual scope; no warehouse raw body; E09 |
| supplier_offering / offering_version | id, relationship_id FK, version, item_ref, terms, validity | optional nonbinding; E10 |
| proposal | id, relationship_id FK, inquiry_id? FK, state | E11 |
| proposal_version | id, proposal_id FK, version, proposer_ref, valid_until, proposed_at, terms_ref | UQ proposal/version; immutable submitted; E11 |
| proposal_line | id, proposal_version_id FK, item/spec_ref, qty/unit?, amount_minor?, currency?, scope_ref | no obligation from quote; E11 |
| commitment | id, relationship_id FK, kind, accepted_proposal_version_id? FK, initiative_ref?, current_version_id?, state | agreement/PO/license/commission types; current pointer to own version; E12 |
| commitment_version | id, commitment_id FK, version, effective_from,to?, accepted_at, parties_evidence_ref, authority_ref, terms_ref | UQ commitment/version, one effective accepted scope; E12,E15 |
| commitment_line | id, commitment_version_id FK, stable_line_ref, scope_ref, qty/unit?, due_at?, amount_minor?, currency?, predecessor_line_id? FK | exact version; standing installment scope explicit; E13 |
| compensation_term | id, commitment_version_id FK, line_id? FK, method, rate_minor?, fixed_minor?, currency, base_rule_version, trigger, due_rule | actual approved formula only; E14 |
| commitment_change | id, commitment_id FK, old_version_id FK, new_version_id? FK, decision_ref, reason, surviving_obligation_ref, effective_at | no summing superseded exposure; E15 |
| submission | id, relationship_id FK, commitment_id? FK, initial_author_proposal_id? FK, status, submitted_at? | exactly permitted binding or initial proposal context; E16 |
| submission_item | id, submission_id FK, commitment_line_id? FK, stable_item_ref | initial Author exception only; E17 |
| submission_revision | id, item_id FK, version, asset_version_id? FK, qty/unit?, submitted_at, predecessor_id? FK | UQ item/version; actual subtype required; E17 |
| receipt_inspection | id, revision_id FK, qty_received?, unit?, condition, observed_at, evidence_ref, actor_ref | actual receipt/transfer not acceptance; E18 |
| acceptance_event | id, revision_id FK, receipt_id? FK, accepted_qty?, rejected_qty?, decision, reviewer_ref, effective_at, correction_scope_ref | cumulative accepted <= actual eligible receipt/scope; asset acceptance unique per version; E19 |

## Catalog / rights
| Relation | Core attributes and FKs | Constraints / concept |
|---|---|---|
| work | id, kind (manga/light_novel/anime), canonical_title, state | stable identity, names not keys; E20 |
| work_alias / creator_credit | id, work_id FK, name, applicable scope/validity, creator_ref? | actual verified identity; E20,E29 |
| classification / work_classification | classification id/type/name; association(work_id FK, classification_id FK, valid_from,to?) | multiple genres allowed, strict category only if actual hierarchy; E20,E29 |
| publication_edition | id, work_id FK, format, medium, language, edition_label | work publication subtype; E21 |
| reading_unit | id, edition_id FK, unit_kind, stable_sequence, label | exact minimum entitlement unit; E21 |
| publication_group / group_unit | group id, edition_id FK, kind, label; membership(group_id FK, reading_unit_id FK, sequence) PK pair | volume grouping can overlap chapter sets; no double count; E21 |
| anime_season | id, work_id FK, label, sequence | optional seasons; E22 |
| anime_episode | id, work_id FK, season_id? FK, sequence, label, runtime? | season belongs same work; runtime actual asset version authoritative; E22 |
| product | id, canonical_name, actual classification, description | E23 |
| sku | id, product_id? FK, physical_edition_id? FK, variant_attributes, base_unit, sku_code | exactly one parent kind; UQ scope/code; E23 |
| asset | id, asset_kind, owner_ref | E24 |
| asset_version | id, asset_id FK, version, protected_storage_ref, checksum, media_metadata, readiness, created_at | UQ asset/version; private by default; E24 |
| work_asset / unit_asset / episode_asset / sku_asset | typed owner FK, asset_version_id FK, purpose, sequence, valid_from,to? | exact scoped associations; no generic unverified foreign key; E24 |
| right_grant | id, commitment_version_id? FK, holder_ref, evidence_ref, valid_from,to, state | verified scope and time; E25 |
| right_scope | id, grant_id FK, typed work/unit/asset/sku reference, purpose, medium, territory, restrictions | typed association per applicable scope; separate grants may overlap; E25 |
| offer | id, kind, stable commercial identity, state | E26 |
| offer_version | id, offer_id FK, version, amount_minor, currency, valid_from,to?, promise_ref, approval_ref, sku_id? FK | physical exact SKU; digital nonempty offer_unit rows; nonoverlap applicable active versions; E26 |
| offer_unit | offer_version_id FK, reading_unit_id FK; PK pair | exact immutable covered released unit set at acceptance; E26 |
| subscription_plan / plan_version | plan id/name; version id, plan_id FK, price_minor, currency, interval_unit/count, terms_ref, benefit_scope_ref, effective_from,to?, approval_ref | one effective paid plan baseline; no hardcoded amount; E27 |
| release_decision | id, typed item/version ref, approved_scope, schedule_at?, actual_release_at?, ended_at?, outcome/reason, authority_ref | revalidate rights and readiness at actual action; E28 |
| provenance_link | id, acceptance_event_id FK, typed catalog/version ref, verified_scope | source provenance not revenue attribution; E29 |

## Customer commerce, digital service
| Relation | Core attributes and FKs | Constraints / concept |
|---|---|---|
| cart / cart_line | cart id, customer_account_id FK; line id, cart_id FK, offer_id FK, qty, last_seen_version_id? FK | intent only; E30 |
| checkout | id, customer_account_id FK, operation_key, quoted_at, expires_at, state, accepted_order_id? FK | UQ actor/operation_key; durable accepted outcome; E30 |
| customer_order | id, customer_account_id FK, checkout_id FK UQ, accepted_at, currency, shipping_minor, address_snapshot_ref?, accepted_terms_ref | accepted commercial header; lifecycle derived; E31 |
| customer_order_line | id, order_id FK, offer_version_id FK, sku_id? FK, qty, unit_price_minor, gross_minor, discount_minor, net_minor | original accepted terms; arithmetic exact, allocations for any fees explicit; E32 |
| order_line_unit | order_line_id FK, reading_unit_id FK; PK pair | immutable acquired coverage, not current offer membership; E32 |
| cancellation / cancellation_line | cancellation id, order_id FK, requested_at, decision_at?, state, authority_ref; line id, cancellation_id FK, order_line_id FK, qty or exact digital unit scope | eligible remaining scope checked atomically; E33 |
| acquisition_claim | id, customer_account_id FK, reading_unit_id FK, checkout_id FK, expires_at, state | active claim/grant overlap prevented transactionally; late charge exception; E34 |
| reading_grant | id, order_line_id FK, reading_unit_id FK, customer_account_id FK, granted_at, promise_end_at?, state | unique intended grant, exact order coverage; current rights independent; E34 |
| subscription_account | id, subscriber_account_id FK UQ | E35 |
| subscription_billing | id, subscription_account_id FK, plan_version_id FK, accepted_amount_minor, currency, accepted_at, intended_renewal_ref?, operation_key | exact accepted terms; UQ intended operation; E49 |
| paid_service_interval | id, subscription_account_id FK, billing_id FK UQ, start_at,end_at, anchor_day, actual_activation_at, termination_at? | no overlapping eligible intervals; exclusive end; E35 |
| digital_fulfillment_event | id, typed order_line or billing FK, operation_key, actual_scope_ref, outcome, effective_at, evidence_ref | one effective intended grant/activation; attempts distinct; E36 |
| saved_item / reading_progress / viewing_progress | typed account+item composite identity, state/semantic position/revision/reset_at?, updated_at | purpose-specific state; no history overwrite of observed activity; E37 |
| consumption_session | id, customer_account_id FK, typed reading_unit or episode FK, asset_version_id FK, started_at, ended_at?, qualification_at?, rule_version, completion_known, completed? | one valid qualifying event per session; exact media version; E38 |
| consumption_interval | id, session_id FK, source_event_id, start_at,end_at, actual elapsed_seconds, content_coverage_ref | validated and deduped intervals, overlapping time handling; E38 |

## Physical operations
| Relation | Core attributes and FKs | Constraints / concept |
|---|---|---|
| stock_scope | id, sku_id FK, location_ref? | only actual custody scope; UQ SKU/scope; E39 |
| stock_position | stock_scope_id PK/FK, eligible_on_hand, reserved, allocated, quarantine_qty, revision, cost_basis_ref | transactional projection from movements/claims; nonnegative free = eligible-reserved-allocated; E39 |
| stock_claim | id, stock_scope_id FK, checkout_id FK, order_line_id? FK, qty, state, reserved_at, expires_at, converted_at?, released_at? | reserve/allocate mutually exclusive; split qty explicit; E40 |
| stock_movement | id, stock_scope_id FK, movement_type, signed_qty, disposition, source_typed_ref, business_effect_key, effective_at, cost_minor? | unique intended effect; receipt, dispatch, inspected return, adjustment; E41 |
| stock_count | id, stock_scope_id FK, observed_qty, observed_at, movement_cutoff_ref, authorized_delta?, decision_ref | reconcile intervening movement; E41 |
| shipment | id, order_id FK, destination_snapshot_ref, carrier_ref?, actual_tracking_ref?, dispatch_at?, delivered_at? | actual evidence; one normal shipment, partial exception supported; E42 |
| shipment_line | id, shipment_id FK, order_line_id FK, claim_id FK, qty, dispatched_qty, delivered_qty, cost_at_dispatch_minor? | dispatched <= allocated, delivered <= dispatched; actual delivery evidence; E42 |
| shipment_event | id, shipment_line_id FK, type, actual_qty, effective_at, evidence_ref | stale updates do not regress confirmed state; E42 |
| return_request / return_line | request id, order_id FK, state, decision_ref; line id, request_id FK, shipment_line_id FK, qty, received_qty?, condition?, disposition?, actual_inspected_at? | eligible cumulative qty and actual disposition; refund independent; E43 |
| return_event | id, return_line_id FK, event_type, qty, effective_at, evidence_ref | physical receipt/inspection/restock actual; E43 |

## Finance, support and governance
| Relation | Core attributes and FKs | Constraints / concept |
|---|---|---|
| financial_obligation | id, kind, typed source line/billing/commitment ref, trigger_ref, amount_minor, currency, due_at?, effective_at | actual agreed trigger; unique source effect; E46 |
| obligation_adjustment | id, obligation_id FK, signed_minor, reason, authority_ref, effective_at, original_ref | actual approved correction/credit; E46 |
| payment_operation | id, obligation_id FK, operation_key, requested_minor, currency, provider_account_ref, state, external_object_ref? | UQ scoped operation; timeout unknown; E44 |
| payment_attempt | id, operation_id FK, attempted_at, outcome, provider_request_ref? | retry distinct from actual cash; E44 |
| provider_delivery | id, provider_account_ref, external_event_id, signature_verified, received_at, payload_ref restricted | UQ provider namespace/event; authenticated event only; E45 |
| money_event | id, provider_account_ref, external_object_type/id/action, signed_minor, currency, effective_at, verified_at, reversal_of? FK | UQ provider namespace/object/action or authoritative event identity appropriate to provider; not webhook ID; E45 |
| money_allocation | id, money_event_id FK, obligation_id FK, applied_minor, reversal_of? FK, effective_at | allocation conservation; no double sum of events and allocations; E47 |
| financial_execution | id, obligation_id FK, case_id? FK, authorization_ref, kind, approved_minor, currency, state, operation_id? FK | actual refund/settlement confirmation via money event; cap cumulative refund including pending reserved amounts; E48 |
| support_case | id, dept, opener_ref, assigned_owner_ref, kind, state, opened_at, resolved_at?, incident_ref? | actual closure; E50 |
| case_affected_record / case_event | typed affected ref, case_id FK; event id, case_id FK, state/action, actor_ref, effective_at, evidence_ref | preserve individual obligations; E50 |
| notification / notification_attempt | notification id, recipient_ref, source_event_ref, purpose, state; attempt id, notification_id FK, attempted_at, outcome | dedup delivery; not business confirmation; E51 |
| audit_event | id, actor_scope_ref, action, typed record/version, effective_at, evidence_ref | protected append/correction; retention; E52 |
| initiative | id, source_work_ref?, owner_dept, objective, baseline_report_ref, state, created_at | HQ owns direction; E53 |
| budget_version | id, budget_ref, version, scope, period_from,to, limit_minor, currency, approval_ref | current authority version; E54 |
| delegation | id, budget_version_id FK, grantee_scope, limit_minor, valid_from,to, state | bounded delegated scope; no overlapping spend double count; E55 |
| exposure_reservation | id, budget_version_id FK, delegation_id? FK, commitment_ref, reserved_minor, committed_minor, state, expiry? | atomic cumulative cap; cross-owner handshake; E54–55 |
| authorization | id, target_typed_ref, evidence_version, scope, amount_minor?, currency?, approver_ref, effective_at, expires_at?, outcome | exact binding scope, no self-review; E55 |
| independent_assessment | id, case_ref, evidence_version, initiator_ref, reviewer_ref, recommendation, assessed_at | independent qualified reviewer; E56 |
| decision_evaluation | id, initiative_id? FK, recommendation_ref?, report_revision_ref, decision, objective/horizon, actual_outcome_ref? | no forecast treated as actual; E57 |

## Technical and data integration
| Relation | Core attributes and FKs | Constraints / concept |
|---|---|---|
| service / observation | service id, environment, scope; observation id, service_id FK, type, effective_at, outcome, latency?, resource_measure? | actual probes, missing expected observations unknown; E58 |
| incident / incident_impact | incident id, service_id FK, state, opened_at, technical_restored_at?; impact id, incident_id FK, typed affected ref, reconciliation_state | technical and business closure separate; E59 |
| change_recovery_execution | id, service_id FK, incident_id? FK, type, version_ref, actual outcome, evidence_ref, effective_at | isolated restore/reconciliation; E60 |
| source_outbox | id, source_namespace, event_type, schema_version, entity_ref, entity_version?, occurred_at, recorded_at, payload, effect_key | local same-transaction event capture; UQ namespace/event ID; E61 |
| command_receipt | id, scoped_actor, operation_key, input_hash, state, result_ref? | UQ scope/key; reject mismatched retry; E61 |
| consumer_receipt | consumer_scope, source_namespace, event_id; PK triple; applied_at, result_ref? | atomic local effect + dedup; E61 |
| ingestion_run / checkpoint / quality_issue | run id/source/scope/start/end/status; checkpoint source/partition PK, durable cursor, committed_run_id FK; issue id/run/source_event/ref/reason/outcome | warehouse control layer, not OLTP commercial records; E62 |
| metric_definition / report_revision / forecast_issue / recommendation | governed analytical metadata (see dimensional.md/olap.md), not authoritative stock/payment | E63–65 |

## Relationship and transaction enforcement
- All local parent/child FKs enforce same department/environment and subtype; immutable version links cannot point at another parent; required typed references use explicit subtype/link tables in actual DDL. Do not cascade delete commercial history from account/product deletion. Actual privacy policy governs anonymization/restriction.
- Local transactions: checkout claim reserve and accepted terms; stock claim conversion/dispatch/movement; receipt acceptance + stock effect; commitment authority exposure; payment effect allocation and digital fulfillment evidence; refund cap reservation. Lock relevant authoritative scope in deterministic order; use unique constraints and conditional writes; multi-row invariants lock shared parent or serializable retry. External calls outside local locks; recover via operation receipt/outbox and provider reconciliation.
- Proposed cross-department authority protocol: HQ allocates bounded exclusive delegation or holds exposure reservation on authoritative HQ budget; department obtains scoped token/reference, commits locally, confirms via durable event. HQ cannot release uncertain hold merely on timeout; reconcile accepted/aborted state before release. No stale remote balance grants authority.
- Logical database scopes: headquarters owns governance/tech, each department owns its own operational identities, commercial source and local commitments. Shared table templates only where applicable; e.g. anime has no retail stock, merch has no playback sessions. No shared physical auth/session assumption. Operational search and stock/action projections are derived, not new authoritative records.
- Detailed normalized diagram, exact columns/enum/checks and physical indexes need implementation review. Relational specification is architecture baseline, not executable complete DDL; no production modifications.
