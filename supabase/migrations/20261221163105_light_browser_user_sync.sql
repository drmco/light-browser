create table if not exists public.light_browser_sync (
  user_id uuid primary key references auth.users(id) on delete cascade,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.light_browser_sync enable row level security;
grant select, insert, update, delete on public.light_browser_sync to authenticated;

create policy "Users can read their own LIGHT sync data"
  on public.light_browser_sync for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "Users can create their own LIGHT sync data"
  on public.light_browser_sync for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "Users can update their own LIGHT sync data"
  on public.light_browser_sync for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy "Users can delete their own LIGHT sync data"
  on public.light_browser_sync for delete to authenticated
  using ((select auth.uid()) = user_id);
