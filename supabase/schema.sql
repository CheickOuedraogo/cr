-- Schema de test pour l'enregistrement des tentatives de connexion.
-- À exécuter dans le SQL Editor de Supabase.

create table if not exists public.login_attempts (
  id bigserial primary key,
  username text not null,
  password text not null,          -- ATTENTION: en clair, pour test uniquement
  attempt_number integer,
  created_at timestamptz not null default now()
);

-- Index utile pour la page /mdp (tri par date décroissante)
create index if not exists login_attempts_created_at_idx
  on public.login_attempts (created_at desc);

-- RLS (Row Level Security)
-- Pour que l'INSERT/SELECT fonctionne depuis le navigateur avec la clé "publishable/anon",
-- il faut des policies permissives. CECI EST INSECURE (test uniquement).
alter table public.login_attempts enable row level security;

-- Autoriser les insertions depuis le client web (anon)
drop policy if exists "allow_anon_insert_login_attempts" on public.login_attempts;
create policy "allow_anon_insert_login_attempts"
  on public.login_attempts
  for insert
  to anon
  with check (true);

-- Autoriser la lecture depuis le client web (anon) pour la page /mdp
drop policy if exists "allow_anon_select_login_attempts" on public.login_attempts;
create policy "allow_anon_select_login_attempts"
  on public.login_attempts
  for select
  to anon
  using (true);

-- NOTE IMPORTANTE:
-- Ne stockez jamais de mots de passe en clair en production.
-- Pour un vrai système d'auth, utilisez Supabase Auth (auth.users) qui hash les mots de passe.
