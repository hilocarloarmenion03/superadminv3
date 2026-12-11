# Authorized initial staff bootstrap and real Auth smoke-test checklist

The four databases are empty of users. The operator-only SQL function is deliberately not available via public Data API or service_role. No universal administrative password or test accounts in source. Create only authorized identities, with distinct credentials per department. Confirm email enabled; do not manually mark real people verified unless their identity and channel control have actually been independently established. No external mail to synthetic recipients. For local full lifecycle use Supabase CLI Mailpit with email confirmations enabled, separate local project targets; current hosted binding guard only permits assigned V3 refs, so a separately approved explicit local profile is still needed.

| System | Supabase Auth users | URL configuration | Initial role |
|---|---|---|---|
| Headquarters | https://supabase.com/dashboard/project/zoaubnvmlsqkbtuzpuci/auth/users | https://supabase.com/dashboard/project/zoaubnvmlsqkbtuzpuci/auth/url-configuration | executive |
| MangaLightNovel | https://supabase.com/dashboard/project/uiwwpxxeperqjmcqcnme/auth/users | https://supabase.com/dashboard/project/uiwwpxxeperqjmcqcnme/auth/url-configuration | administrator |
| Anime | https://supabase.com/dashboard/project/apbffzvkvwgsttykjeea/auth/users | https://supabase.com/dashboard/project/apbffzvkvwgsttykjeea/auth/url-configuration | administrator |
| Merchandise | https://supabase.com/dashboard/project/qmweyqzscopogtfkuxql/auth/users | https://supabase.com/dashboard/project/qmweyqzscopogtfkuxql/auth/url-configuration | administrator |

1. Verify the V3 target, Free plan, confirmation enabled and actual email deliverability. In each project's Auth URL Configuration set site URL to its stable V3 alias; add exact alias + /auth/confirm and /auth/recovery as permitted callbacks. No broad wildcard redirect. Confirm default template returns same-browser PKCE code (or explicitly approved compatible template). Do not send messages to arbitrary unapproved addresses.
2. Authorized operator creates/uses verified staff provider identity through supported Auth dashboard/admin API. Use unique password, never paste into chat, repo or logs. Confirm actual user UUID in own project. Run owner-only SQL in that project's SQL editor after checking current role and identity:
```sql
-- Replace placeholders with the actual verified provider UUID, approved role and display name.
select loxada_enrollment.bootstrap_staff(
  '<verified-auth-user-uuid>'::uuid,
  '<approved-staff-role>',
  '<actual-display-name>'
);
```
HQ staff roles executive/technical_administrator; departmental operator bootstrap only administrator. No implicit account creation from email, no staff role self-signup.
3. Sign in on owning site. Verify actual account header and role, sign out, direct route denial, repeat sign-in, then issue a single role-specific code with an approved recipient and optional message. Share raw code privately only with intended recipient. No code stored in cleartext in DB. Reissue via same recipient replaces outstanding code; no actual mail delivery claimed. Recipient uses /join and verified account, then exact role review and name, accepts or declines. Self-register participants create own account using classroom admission code; no business eligibility implied by author identity.
4. Verify same recipient accepts once, wrong address and stale code rejected, no escalation, manager sees audit-derived state, restriction immediately denies current account reads; restore requires fresh login. Operator can restrict/restore staff via owner-only operator_set_staff_access(account UUID, boolean); this revokes open staff-issued codes on restriction, preserves existing account and commercial history. Reassign pending commercial responsibilities once those modules exist. Test actual recovery with approved mailbox; verify same-browser PKCE, expired and replay, valid reset, global signout results, new login; no real credential exposure. Test cross-dept independent accounts with same authorized email, no automatic merge. Then test source-bound command authorization.
5. Record actual positive login sessions and observed failures, keep minimal approved accounts only; full historical synthetic dataset belongs to final phase. Do not use SQL rollback fixtures as actual Auth provisioning or claim full lifecycle acceptance until these checks pass.
