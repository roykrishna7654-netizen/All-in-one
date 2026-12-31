-- BengalAssist production foundation schema (Supabase PostgreSQL)
-- Run once in Supabase SQL Editor. Review policies before production launch.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text not null default '', preferred_language text not null default 'bn' check(preferred_language in ('bn','hi','en')),
 avatar_url text, bio text, role text not null default 'user' check(role in ('user','moderator','admin')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.module_activity (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 module_slug text not null, action text not null, metadata jsonb not null default '{}'::jsonb, created_at timestamptz not null default now()
);
create table if not exists public.bookmarks (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 module_slug text not null, item_key text not null, created_at timestamptz not null default now(), unique(user_id,module_slug,item_key)
);
-- Flexible records used by module workflows; keep private by default.
create table if not exists public.module_records (
 id uuid primary key default gen_random_uuid(), owner_id uuid not null references auth.users(id) on delete cascade,
 module_slug text not null, title text not null, body jsonb not null default '{}'::jsonb,
 visibility text not null default 'private' check(visibility in ('private','public','unlisted')),
 status text not null default 'active', created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index if not exists module_records_module_idx on public.module_records(module_slug,created_at desc);
create index if not exists module_records_owner_idx on public.module_records(owner_id,created_at desc);
create table if not exists public.reports (
 id uuid primary key default gen_random_uuid(), reporter_id uuid references auth.users(id) on delete set null,
 target_table text not null, target_id uuid, reason text not null, details text,
 status text not null default 'open' check(status in ('open','reviewing','resolved','rejected')), created_at timestamptz not null default now()
);
create table if not exists public.notifications (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 title text not null, message text not null, read_at timestamptz, created_at timestamptz not null default now()
);
create table if not exists public.payments (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete restrict,
 provider text not null, provider_order_id text unique, provider_payment_id text,
 amount_paise bigint not null check(amount_paise>0), currency text not null default 'INR',
 status text not null default 'created' check(status in ('created','pending','paid','failed','refunded')),
 created_at timestamptz not null default now()
);
-- Auth user profile creation.
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin insert into public.profiles(id,display_name) values(new.id,coalesce(new.raw_user_meta_data->>'display_name','')); return new; end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();

-- RLS: users can only access their own private data. Public module records are readable by signed-in users.
alter table public.profiles enable row level security;
alter table public.module_activity enable row level security;
alter table public.bookmarks enable row level security;
alter table public.module_records enable row level security;
alter table public.reports enable row level security;
alter table public.notifications enable row level security;
alter table public.payments enable row level security;

drop policy if exists profiles_read_own on public.profiles;
create policy profiles_read_own on public.profiles for select to authenticated using(auth.uid()=id);
drop policy if exists profiles_insert_own on public.profiles;
create policy profiles_insert_own on public.profiles for insert to authenticated with check(auth.uid()=id);
drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own on public.profiles for update to authenticated using(auth.uid()=id) with check(auth.uid()=id);

drop policy if exists activity_own on public.module_activity;
create policy activity_own on public.module_activity for all to authenticated using(auth.uid()=user_id) with check(auth.uid()=user_id);
drop policy if exists bookmarks_own on public.bookmarks;
create policy bookmarks_own on public.bookmarks for all to authenticated using(auth.uid()=user_id) with check(auth.uid()=user_id);

drop policy if exists records_read on public.module_records;
create policy records_read on public.module_records for select to authenticated using(owner_id=auth.uid() or visibility='public');
drop policy if exists records_insert on public.module_records;
create policy records_insert on public.module_records for insert to authenticated with check(owner_id=auth.uid());
drop policy if exists records_update on public.module_records;
create policy records_update on public.module_records for update to authenticated using(owner_id=auth.uid()) with check(owner_id=auth.uid());
drop policy if exists records_delete on public.module_records;
create policy records_delete on public.module_records for delete to authenticated using(owner_id=auth.uid());

drop policy if exists reports_submit on public.reports;
create policy reports_submit on public.reports for insert to authenticated with check(reporter_id=auth.uid());
drop policy if exists reports_read_own on public.reports;
create policy reports_read_own on public.reports for select to authenticated using(reporter_id=auth.uid());
drop policy if exists notifications_own on public.notifications;
create policy notifications_own on public.notifications for select to authenticated using(user_id=auth.uid());
create policy notifications_update_own on public.notifications for update to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists payments_read_own on public.payments;
create policy payments_read_own on public.payments for select to authenticated using(user_id=auth.uid());
-- IMPORTANT: payments are inserted/updated only by trusted server-side functions using service role.

-- Admin role is assigned manually by project owner in SQL Editor after verifying the account:
-- update public.profiles set role='admin' where id='AUTH_USER_UUID';
-- Do not expose service_role key in browser code.
