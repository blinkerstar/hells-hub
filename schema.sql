-- Ejecuta en Supabase SQL Editor. No coloques service_role en el navegador.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  role text not null default 'user' check (role in ('user','admin')),
  membership_status text not null default 'free' check (membership_status in ('free','active','cancelled','expired')),
  created_at timestamptz not null default now()
);
create table if not exists public.downloads (
  id bigint generated always as identity primary key,
  user_id uuid references auth.users(id) on delete set null,
  content_id text not null,
  created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
alter table public.downloads enable row level security;
create or replace function public.is_admin() returns boolean language sql stable security definer set search_path = '' as $$
 select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;
drop policy if exists "Users read own profile" on public.profiles;
create policy "Users read own profile" on public.profiles for select to authenticated using (auth.uid() = id or public.is_admin());
drop policy if exists "Users update own display name" on public.profiles;
create policy "Users update own profile" on public.profiles for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);
drop policy if exists "Admins manage profiles" on public.profiles;
create policy "Admins manage profiles" on public.profiles for all to authenticated using (public.is_admin()) with check (public.is_admin());
-- Impide elevar permisos o cambiar Premium desde el cliente público.
create or replace function public.protect_profile_privileges() returns trigger language plpgsql security definer set search_path = '' as $$
begin
 if (new.role is distinct from old.role or new.membership_status is distinct from old.membership_status)
    and coalesce(auth.role(), '') <> 'service_role' and current_user <> 'postgres' and not public.is_admin() then
   raise exception 'Role and membership can only be changed by trusted administration.';
 end if;
 return new;
end; $$;
drop trigger if exists protect_profile_privileges_trigger on public.profiles;
create trigger protect_profile_privileges_trigger before update on public.profiles for each row execute function public.protect_profile_privileges();
drop policy if exists "Users insert own downloads" on public.downloads;
create policy "Users insert own downloads" on public.downloads for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users read own downloads" on public.downloads;
create policy "Users read own downloads" on public.downloads for select to authenticated using (auth.uid() = user_id or public.is_admin());
-- Crea perfiles automáticamente al registrarse.
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path = '' as $$
begin
 insert into public.profiles (id, display_name) values (new.id, coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email,'@',1)));
 return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
-- Asigna el rol admin manualmente desde el SQL Editor a un UUID de confianza:
-- update public.profiles set role = 'admin' where id = 'UUID-DE-TU-CUENTA';

-- Datos de contenido administrables desde el panel.
create table if not exists public.categories (
 id bigint generated always as identity primary key,
 name text not null,
 slug text not null unique,
 description text not null default '',
 created_at timestamptz not null default now()
);
create table if not exists public.content_items (
 id bigint generated always as identity primary key,
 title text not null,
 category_slug text not null,
 description text not null default '',
 resource_url text,
 is_premium boolean not null default false,
 created_at timestamptz not null default now()
);
create table if not exists public.announcements (
 id bigint generated always as identity primary key,
 title text not null,
 body text not null default '',
 published boolean not null default false,
 created_at timestamptz not null default now()
);
create table if not exists public.songs (
 id bigint generated always as identity primary key,
 title text not null,
 artist text not null default '',
 audio_url text not null,
 cover_url text,
 created_at timestamptz not null default now()
);
alter table public.categories enable row level security;
alter table public.content_items enable row level security;
alter table public.announcements enable row level security;
alter table public.songs enable row level security;
create policy "Public read categories" on public.categories for select to anon, authenticated using (true);
create policy "Admins manage categories" on public.categories for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "Public read nonpremium content" on public.content_items for select to anon, authenticated using (not is_premium or (auth.uid() is not null and exists(select 1 from public.profiles p where p.id=auth.uid() and p.membership_status='active')) or public.is_admin());
create policy "Admins manage content" on public.content_items for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "Public read published announcements" on public.announcements for select to anon, authenticated using (published or public.is_admin());
create policy "Admins manage announcements" on public.announcements for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "Public read songs" on public.songs for select to anon, authenticated using (true);
create policy "Admins manage songs" on public.songs for all to authenticated using (public.is_admin()) with check (public.is_admin());
-- Devuelve solo agregados públicos, nunca información personal.
create or replace function public.get_public_stats() returns jsonb language sql stable security definer set search_path = '' as $$
 select jsonb_build_object(
  'users_count',(select count(*) from public.profiles),
  'downloads_count',(select count(*) from public.downloads),
  'premium_count',(select count(*) from public.profiles where membership_status='active')
 );
$$;
grant execute on function public.get_public_stats() to anon, authenticated;
