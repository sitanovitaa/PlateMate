-- User profiles table
-- Stores user health data, fitness goals, and calculated metrics
create table if not exists public.user_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  gender text not null check (gender in ('male', 'female', 'other')),
  age integer not null check (age >= 1 and age <= 120),
  weight numeric not null check (weight >= 20 and weight <= 300),
  height numeric not null check (height >= 50 and height <= 250),
  activity_level text not null check (activity_level in ('sedentary', 'light', 'moderate', 'active', 'very_active')),
  goal text not null check (goal in ('lose', 'maintain', 'gain')),
  bmr numeric not null,
  tdee numeric not null,
  target_calories integer not null check (target_calories >= 500 and target_calories <= 10000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Unique constraint: one profile per user
create unique index if not exists user_profiles_id_key
  on public.user_profiles (id);

-- Enable row level security
alter table public.user_profiles enable row level security;

-- Policies for user_profiles table
create policy "User profiles are viewable by owner"
  on public.user_profiles for select
  using (auth.uid() = id);

create policy "User profiles are insertable by owner"
  on public.user_profiles for insert
  with check (auth.uid() = id);

create policy "User profiles are updatable by owner"
  on public.user_profiles for update
  using (auth.uid() = id);

-- Function to automatically update updated_at timestamp
create or replace function update_updated_at_column()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

-- Trigger to automatically update updated_at
create trigger update_user_profiles_updated_at
  before update on public.user_profiles
  for each row
  execute function update_updated_at_column();
