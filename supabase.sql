create table if not exists public.entitlements (
  email text primary key,
  paid boolean not null default false,
  stripe_session text,
  created_at timestamptz not null default now()
);

alter table public.entitlements enable row level security;
