-- Trackpot: one row per signed-in person, holding their wallets and history.
-- Run once in Supabase > SQL Editor > New query > Run.

create table if not exists public.wallet_state (
  user_id    uuid primary key default auth.uid() references auth.users(id) on delete cascade,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

-- Row Level Security: each person can only see and change their own row.
alter table public.wallet_state enable row level security;

drop policy if exists "read own" on public.wallet_state;
drop policy if exists "add own" on public.wallet_state;
drop policy if exists "change own" on public.wallet_state;

create policy "read own"   on public.wallet_state for select to authenticated using (auth.uid() = user_id);
create policy "add own"    on public.wallet_state for insert to authenticated with check (auth.uid() = user_id);
create policy "change own" on public.wallet_state for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
-- No delete policy: history can't be deleted from the app.

revoke all on public.wallet_state from anon;
grant select, insert, update on public.wallet_state to authenticated;
