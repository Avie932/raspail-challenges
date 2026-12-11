-- =====================================================================
-- Raspail Challenges : installation de la base Supabase
-- À coller en entier dans Supabase > SQL Editor > New query, puis « Run ».
-- IMPORTANT : créez d'abord le compte admin (Authentication > Users),
-- car ce script donne les droits admin aux comptes qui existent déjà.
-- On peut relancer ce script sans risque.
-- =====================================================================

-- 1. Une seule table qui range toutes les données de l'appli
create table if not exists public.docs (
  collection text not null,
  id         text not null,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (collection, id)
);

-- 2. La liste des administrateurs (les comptes déjà créés)
create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);
insert into public.admins (user_id) select id from auth.users on conflict do nothing;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.admins where user_id = auth.uid())
$$;

-- 3. Protection : tout le monde lit, seul l'admin écrit
alter table public.docs   enable row level security;
alter table public.admins enable row level security;   -- aucune règle : invisible depuis le site

drop policy if exists "lecture publique" on public.docs;
drop policy if exists "admin ajoute"     on public.docs;
drop policy if exists "admin modifie"    on public.docs;
drop policy if exists "admin supprime"   on public.docs;

create policy "lecture publique" on public.docs for select to anon, authenticated
  using (collection in ('teams','employees','challenges','scores','chat'));
create policy "admin ajoute" on public.docs for insert to authenticated
  with check (public.is_admin() and collection in ('teams','employees','challenges','scores','chat'));
create policy "admin modifie" on public.docs for update to authenticated
  using (public.is_admin())
  with check (public.is_admin() and collection in ('teams','employees','challenges','scores','chat'));
create policy "admin supprime" on public.docs for delete to authenticated
  using (public.is_admin());

-- 3b. Autoriser le site à lire (et l'admin connecté à écrire) ; les règles ci-dessus filtrent
grant usage on schema public to anon, authenticated;
grant select on public.docs to anon, authenticated;
grant insert, update, delete on public.docs to authenticated;
grant execute on function public.is_admin() to anon, authenticated;

-- 4. Le direct (classement et chat mis à jour sans recharger)
alter table public.docs replica identity full;
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null;
end $$;

-- 5. Les fichiers d'aide des challenges (lecture publique, dépôt par l'admin)
insert into storage.buckets (id, name, public, file_size_limit)
values ('aide', 'aide', true, 52428800)
on conflict (id) do nothing;

drop policy if exists "aide admin ajoute"   on storage.objects;
drop policy if exists "aide admin modifie"  on storage.objects;
drop policy if exists "aide admin supprime" on storage.objects;
create policy "aide admin ajoute" on storage.objects for insert to authenticated
  with check (bucket_id = 'aide' and public.is_admin());
create policy "aide admin modifie" on storage.objects for update to authenticated
  using (bucket_id = 'aide' and public.is_admin());
create policy "aide admin supprime" on storage.objects for delete to authenticated
  using (bucket_id = 'aide' and public.is_admin());

-- 6. Reprise des challengers déjà saisis dans l'ancienne version
insert into public.docs (collection, id, data) values
  ('employees','1gdsn14jkhkj','{"id":"1gdsn14jkhkj","pseudo":"Loubna","firstName":"Loubna","lastName":"","emoji":"💎","active":true,"teamId":null}'),
  ('employees','20th88egi7s1','{"id":"20th88egi7s1","pseudo":"Soso","firstName":"Soso","lastName":"","emoji":"🦊","active":true,"teamId":null}'),
  ('employees','cfjuvvi7knpt','{"id":"cfjuvvi7knpt","pseudo":"Tess","firstName":"Tess","lastName":"","emoji":"😡","active":true,"teamId":null}'),
  ('employees','gp8ltrdqjvmo','{"id":"gp8ltrdqjvmo","pseudo":"Avie","firstName":"Avie","lastName":"","emoji":"⚡","active":true,"teamId":null}'),
  ('employees','txt8mg3hj660','{"id":"txt8mg3hj660","pseudo":"Ced","firstName":"Ced","lastName":"","emoji":"🤠","active":true,"teamId":null}')
on conflict do nothing;

-- Vérification : doit afficher 1 (ou plus) admin
select count(*) as nombre_admins from public.admins;
