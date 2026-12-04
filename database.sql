create extension if not exists pgcrypto;
create table if not exists public.requests (
 id uuid primary key default gen_random_uuid(),
 request_code text unique not null,
 request_type text not null,
 first_name text not null,
 last_name text not null,
 phone text not null check (phone ~ '^09[0-9]{9}$'),
 vehicles jsonb not null default '[]'::jsonb,
 status text not null default 'جدید',
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index if not exists requests_created_at_idx on public.requests(created_at desc);
create index if not exists requests_phone_idx on public.requests(phone);
alter table public.requests enable row level security;
drop policy if exists "public request insert" on public.requests;
create policy "public request insert" on public.requests for insert to anon, authenticated
with check (request_type in ('فروش خودرو','معاوضه خودرو','خرید خودرو') and length(first_name)>0 and length(last_name)>0);
-- Replace this email with the exact admin email before running.
drop policy if exists "admin reads requests" on public.requests;
create policy "admin reads requests" on public.requests for select to authenticated
using ((auth.jwt()->>'email')='REPLACE_WITH_ADMIN_EMAIL');
drop policy if exists "admin updates requests" on public.requests;
create policy "admin updates requests" on public.requests for update to authenticated
using ((auth.jwt()->>'email')='REPLACE_WITH_ADMIN_EMAIL')
with check ((auth.jwt()->>'email')='REPLACE_WITH_ADMIN_EMAIL');
grant insert on public.requests to anon, authenticated;
grant select, update on public.requests to authenticated;
