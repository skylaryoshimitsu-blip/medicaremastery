-- Go live: before the merge
-- Switch the row rules back on for the two tables that had lost them.
alter table public.user_profiles enable row level security;
revoke all on public.user_profiles from anon, authenticated;
grant select, insert, update on public.user_profiles to authenticated;
create policy "Users can read own profile" on public.user_profiles for select to authenticated using (id = (select auth.uid()));
create policy "Users can insert own profile" on public.user_profiles for insert to authenticated with check (id = (select auth.uid()));
create policy "Users can update own profile" on public.user_profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- Read only from the app: payment status must never be set from a browser.
alter table public.enrollments enable row level security;
revoke all on public.enrollments from anon, authenticated;
grant select on public.enrollments to authenticated;
create policy "Users can read own enrollment, admins all" on public.enrollments for select to authenticated
  using (user_id = (select auth.uid()) or (select public.is_admin()));
