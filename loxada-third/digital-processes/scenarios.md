# Digital process scenario lab
2026-12-11 | 32 targeted conceptual cases; not executed tests. DBP.md is the governing process supplement. These cases overlap earlier BPO/warehouse tests intentionally; counts are separate. No actual user accounts or data changed.

| ID | Scenario | Digital process | Required outcome |
|---|---|---|---|
| DP01 | Visitor follows protected library link while signed out | D01/D07 | Sign in then return to authorized record; no redirect to unauthorized account. |
| DP02 | Two registration requests arrive simultaneously | D02/D03 | One intended scoped identity; safe duplicate recovery, no duplicate account activation count. |
| DP03 | User signs up as Buyer and Subscriber with same email | D02/D09 | Two departmental identities allowed under policy; no automatic cross-role session or person merge. |
| DP04 | Verification email delayed; user requests resend | D03 | Valid challenge policy enforced, obsolete challenge rejected where superseded; one verification outcome. |
| DP05 | Invitation forwarded to unintended recipient | D04 | Verify intended recipient/authorized reassignment; no supplier privilege granted merely from link possession. |
| DP06 | Invited supplier already has relevant account | D04 | Verify identity and actual relationship; grant only authorized role, no duplicate or cross-dept takeover. |
| DP07 | Supplier accepts invitation concurrently on two devices | D04 | Exactly one valid activation and acceptance event; second retrieves authoritative outcome. |
| DP08 | Invitation delivery fails but Admin assumes supplier declined | D04/D11 | Failed delivery distinct from decline or expiry; safe resend without changing eligibility. |
| DP09 | Author application rejected while consumer account or draft exists | D05 | Eligibility remains denied, valid independent account/draft treated under policy; no automatic deletion. |
| DP10 | Staff departs while supplier negotiations and exceptional refunds pending | D06/D10 | Revoke access, reassign to qualified authorized owner, preserve review independence. |
| DP11 | Staff permission revoked while cached session remains open | D06/D07 | Protected action rechecks actual authority; no stale privilege. |
| DP12 | Password recovery link replayed after reset | D08 | Expired/used token rejected; affected sessions revoked per policy; history and entitlements preserved. |
| DP13 | Subscriber loses verified email and authenticator | D08/D16 | Approved secure recovery/support, no takeover or disclosure through weak fallback. |
| DP14 | Author changes pen name and Supplier changes verified payee | D09 | Public identity update distinct from legal/payment change; stronger payee verification; historical terms preserved. |
| DP15 | Buyer changes address after existing order accepted | D09 | Current profile changes, historical order address preserved; actual delivery change separately authorized. |
| DP16 | User closes account with unresolved refund or valid entitlement | D10/D18 | Resolve obligations under valid terms; lawful data restriction/deletion, no unjustified retention. |
| DP17 | Supplier restricted but has payable for accepted delivery | D10 | Scope restricted; valid agreement and payable remain for accountable resolution. |
| DP18 | Notification retried after actual transaction succeeded | D11 | Notice may retry/dedup without repeating transaction or falsely changing its outcome. |
| DP19 | Proposal terms change while supplier reviews old copy | D12 | Reject stale acceptance, disclose new version, confirm only valid scope. |
| DP20 | Client disconnects after agreeing to binding terms | D12 | Retrieve actual accepted state, no duplicate agreement. |
| DP21 | Large anime upload fails halfway, then retry resumes | D13 | Preserve valid bytes/metadata as supported, verify integrity; one actual submitted asset. |
| DP22 | Unaccepted supplier file reachable through old link | D13/D14 | Verify asset scope and current authorization, no public exposure. |
| DP23 | Subscriber charged but cannot play because asset is unavailable | D14/D17 | Actual payment and failed service distinguished; recover or resolve, no second charge. |
| DP24 | Reader's old device sends progress after deliberate reset | D15 | Resolve stale state without erasing observed historical engagement. |
| DP25 | Switch from Admin to consumer during draft/export | D07/D15/D19 | Session/draft/export isolated, authorization rechecked before access. |
| DP26 | Locked-out customer needs refund support | D08/D16 | Safe identity verification and relevant evidence retrieval; no inaccessible mandatory account form. |
| DP27 | Provider sends same confirmed payment twice after timeout | D17 | Verified effect once, durable reconciliation, no duplicate access/order. |
| DP28 | Customer requests access/correction of personal data | D18 | Identity verification, scoped request, accountable response; no unrelated records disclosed. |
| DP29 | Approved erasure request followed by restoring old backup | D18/D20 | Apply approved deletion/restriction history before re-exposing affected data; test required across storage/warehouse. |
| DP30 | Admin requests BI report of registration and activation | D02/D03/D05/D19 | Separate attempts, unique scoped registered accounts, verified/activated/eligible counts, cutoff and outcomes; no credentials. |
| DP31 | Tech Admin investigates repeated failed sign-ins | D07/D19/D20 | Scoped security events sufficient for investigation, no raw passwords/reset tokens or commercial spend disclosure. |
| DP32 | Warehouse feed stops during invitation activation | D04/D20 | Source activation remains valid, BI coverage marked incomplete, replay idempotent after recovery. |

## Analytical evidence contract
- Registration: distinct department-scoped identity created at actual event date; failed/duplicate attempts separate technical/security measures; verified contact, activated account and eligible supplier distinct events. Count active accounts only under explicitly defined status/cutoff; never infer paying or engaged customer from registration.
- Invitation: one invitation identity with scoped role/department, issued/accepted/declined/expired/revoked dates and actual delivery status separately; acceptance rate numerator/denominator defined by eligible invitation cohort, resends not new recipients by default. Pending/incomplete cohorts labeled.
- Account restriction and closure: effective state transitions and reasons at minimum necessary granularity; obligation outcome independent. No login deletion directly changes historic sales. Apply approved retention/anonymization, scope and corrections to warehouse.
- Account recovery/security: restrict event-level evidence to authorized operational/security investigation; aggregate service metrics only if justified. No secret credentials, reset/verification codes, session tokens, full addresses or raw private messages in commercial warehouse.
- Digital service: access grant and usable fulfillment, actual qualifying read/view and progress are separate. Notification delivery not transaction completion; attempted and confirmed money distinct. Source effective time, namespace, event identity and verified coverage required; existing C01–C12 and P12 apply.
- Candidate OLAP questions: registrations vs eligible activated accounts by department, role and time; invitation acceptance by role and cohort; paid-but-unfulfilled by service/date/reason; support outcomes by category and period. Each supports actual onboarding/service decisions; no universal tracking or mandatory consumer dashboard. Exact metric contracts and retention validation during architecture. Existing customer ranking remains unchanged.
