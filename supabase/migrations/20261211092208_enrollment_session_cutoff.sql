alter table loxada_hq.account add column session_valid_after timestamptz not null default '-infinity';
create or replace function loxada_enrollment.subject() returns uuid
language sql stable security definer set search_path=pg_catalog
as $$
 select u.id from auth.users u join auth.sessions s on s.user_id=u.id
 where u.id=auth.uid() and u.email_confirmed_at is not null and u.email is not null
 and not coalesce(u.is_anonymous,false)
 and (u.banned_until is null or u.banned_until<=statement_timestamp())
 and s.id::text=auth.jwt()->>'session_id'
 and (s.not_after is null or s.not_after>statement_timestamp())
 and coalesce(auth.jwt()->>'is_anonymous','false')='false'
 and not exists(select 1 from loxada_hq.account a where a.auth_id=u.id and (not a.active or coalesce(s.created_at,'-infinity'::timestamptz)<a.session_valid_after))
$$;

create or replace function loxada_enrollment.set_access(p_id uuid,p_active boolean) returns boolean
language plpgsql security definer set search_path=pg_catalog
as $$
declare a uuid:=loxada_enrollment.manager(); changed uuid;
begin
 if p_active is null or p_id=a then raise exception 'not authorized' using errcode='42501'; end if;
 update loxada_hq.account set active=p_active,session_valid_after=clock_timestamp() where id=p_id and role in ('technical_administrator') and active is distinct from p_active returning id into changed;
 if changed is null then return false; end if;
 insert into loxada_enrollment.audit(action,actor_account,account_id) values(case when p_active then 'restored' else 'restricted' end,a,changed);
 return true;
end $$;

