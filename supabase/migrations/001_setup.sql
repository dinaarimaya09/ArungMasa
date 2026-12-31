-- Aman diulang; tidak menghapus data.
begin;
create table if not exists public.bab(id int primary key, judul text not null);
create table if not exists public.subbab(id text primary key, bab_id int not null references public.bab on delete cascade, urutan int not null, judul text not null, isi jsonb not null default '[]', unique(bab_id,urutan));
alter table public.subbab add column if not exists video jsonb;
create table if not exists public.profiles(id uuid primary key references auth.users on delete cascade);
alter table public.profiles
 add column if not exists name text not null default '', add column if not exists nisn text, add column if not exists school text, add column if not exists grade text,
 add column if not exists registration_code text, add column if not exists avatar_url text, add column if not exists rank text not null default 'Pemula',
 add column if not exists is_verified_belajar_id boolean not null default false, add column if not exists daily_target_minutes int not null default 15,
 add column if not exists reminder_enabled boolean not null default false, add column if not exists reminder_time time not null default '19:00',
 add column if not exists created_at timestamptz not null default now(), add column if not exists updated_at timestamptz not null default now();
create table if not exists public.materi_progress(id bigint generated always as identity primary key, user_id uuid not null references auth.users on delete cascade, materi_id text not null, completed_at timestamptz not null default now());
create unique index if not exists materi_progress_unik on public.materi_progress(user_id,materi_id);
create table if not exists public.quiz_results(id bigint generated always as identity primary key, user_id uuid not null references auth.users on delete cascade, score int not null check(score between 0 and 100), xp int not null default 0, correct_count int not null, total_questions int not null, completed_at timestamptz not null default now());
alter table public.quiz_results add column if not exists bab_id int references public.bab on delete set null;
create index if not exists quiz_results_user on public.quiz_results(user_id,completed_at desc);

create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path='' as $$
begin
 insert into public.profiles(id,name,grade) values(new.id, coalesce(new.raw_user_meta_data->>'name',''), new.raw_user_meta_data->>'grade') on conflict(id) do nothing;
 return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();
insert into public.profiles(id,name,grade) select id, coalesce(raw_user_meta_data->>'name',''), raw_user_meta_data->>'grade' from auth.users on conflict(id) do nothing;

do $$ declare p record; begin
 for p in select policyname,tablename from pg_policies where schemaname='public' and tablename in('bab','subbab','profiles','materi_progress','quiz_results') loop
  execute format('drop policy %I on public.%I',p.policyname,p.tablename);
 end loop; end $$;
alter table public.bab enable row level security;
alter table public.subbab enable row level security;
alter table public.profiles enable row level security;
alter table public.materi_progress enable row level security;
alter table public.quiz_results enable row level security;
revoke all on public.bab,public.subbab,public.profiles,public.materi_progress,public.quiz_results from anon,authenticated;
grant select on public.bab to anon,authenticated;
grant select(id,bab_id,urutan,judul) on public.subbab to anon;
grant select on public.subbab,public.profiles to authenticated;
grant select,insert,delete on public.materi_progress to authenticated;
grant select,insert on public.quiz_results to authenticated;
create policy baca on public.bab for select using(true);
create policy baca on public.subbab for select using(true);
create policy milik on public.profiles for select to authenticated using(auth.uid()=id);
create policy milik on public.materi_progress for all to authenticated using(auth.uid()=user_id) with check(auth.uid()=user_id);
create policy milik on public.quiz_results for all to authenticated using(auth.uid()=user_id) with check(auth.uid()=user_id);
commit;
