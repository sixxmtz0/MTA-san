-- PetClub database schema (run in Supabase SQL Editor)
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  username text unique,
  city text default '',
  bio text default '',
  avatar_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.pets (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  name text not null,
  species text not null default 'Outro',
  breed text default '',
  age text default '',
  photo_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles(id) on delete cascade,
  content text not null,
  image_url text,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.pets enable row level security;
alter table public.posts enable row level security;

create policy "Profiles are publicly readable" on public.profiles for select using (true);
create policy "Members can create their profile" on public.profiles for insert with check (auth.uid() = id);
create policy "Members can update their profile" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);

create policy "Pets are publicly readable" on public.pets for select using (true);
create policy "Members can add their own pets" on public.pets for insert with check (auth.uid() = owner_id);
create policy "Owners can update their pets" on public.pets for update using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
create policy "Owners can delete their pets" on public.pets for delete using (auth.uid() = owner_id);

create policy "Posts are publicly readable" on public.posts for select using (true);
create policy "Members can publish posts" on public.posts for insert with check (auth.uid() = author_id);
create policy "Authors can edit posts" on public.posts for update using (auth.uid() = author_id) with check (auth.uid() = author_id);
create policy "Authors can delete posts" on public.posts for delete using (auth.uid() = author_id);

-- Create a profile automatically after each signup.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name', 'Novo membro'));
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- Optional public storage bucket for pet and post photos.
insert into storage.buckets (id, name, public)
values ('petclub-media', 'petclub-media', true)
on conflict (id) do nothing;

create policy "PetClub media is public" on storage.objects
for select using (bucket_id = 'petclub-media');
create policy "Authenticated members can upload PetClub media" on storage.objects
for insert to authenticated with check (bucket_id = 'petclub-media' and auth.uid() = owner);
