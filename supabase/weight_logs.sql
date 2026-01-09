-- Weight logs table
create table if not exists public.weight_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  weight_kg numeric not null,
  log_date date not null,
  recorded_at timestamptz not null default now(),
  height_cm_snapshot numeric,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists weight_logs_user_date_key
  on public.weight_logs (user_id, log_date);

create index if not exists weight_logs_user_date_idx
  on public.weight_logs (user_id, log_date desc);

alter table public.weight_logs enable row level security;

create policy "Weight logs are viewable by owner"
  on public.weight_logs for select
  using (auth.uid() = user_id);

create policy "Weight logs are insertable by owner"
  on public.weight_logs for insert
  with check (auth.uid() = user_id);

create policy "Weight logs are updatable by owner"
  on public.weight_logs for update
  using (auth.uid() = user_id);

create policy "Weight logs are deletable by owner"
  on public.weight_logs for delete
  using (auth.uid() = user_id);
