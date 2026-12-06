-- =====================================================
-- UangKU - Skema database Supabase
-- Jalankan di: Supabase Dashboard > SQL Editor > New query
-- =====================================================

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null,
  type text not null check (type in ('income', 'expense')),
  icon text not null default 'more_horiz',
  color bigint not null default 4284513675,
  created_at timestamptz not null default now()
);

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  category_id uuid references public.categories(id) on delete set null,
  type text not null check (type in ('income', 'expense')),
  amount numeric(14,2) not null check (amount > 0),
  note text not null default '',
  trx_date date not null default current_date,
  created_at timestamptz not null default now()
);

create index transactions_user_date_idx on public.transactions (user_id, trx_date desc);
create index categories_user_idx on public.categories (user_id);

-- Row Level Security: setiap user hanya bisa akses datanya sendiri
alter table public.categories enable row level security;
alter table public.transactions enable row level security;

create policy "categories_own_data" on public.categories
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create policy "transactions_own_data" on public.transactions
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Realtime: data otomatis sinkron antar device saat demo
alter publication supabase_realtime add table public.categories, public.transactions;

-- Izin akses Data API untuk user yang sudah login.
-- Aman dijalankan berulang. Diperlukan jika opsi
-- "Grant API access to new tables automatically" tidak dicentang saat membuat project.
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.categories to authenticated;
grant select, insert, update, delete on public.transactions to authenticated;
