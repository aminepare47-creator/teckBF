-- ============================================================
-- TechBF — schéma complet v2
-- À exécuter dans Supabase : Dashboard → SQL Editor → New query
-- Si tu avais déjà l'ancien schéma, exécute d'abord la section
-- "MIGRATION" en bas du fichier au lieu de tout recréer.
-- ============================================================

-- ---------- TECHNICIENS ----------
create table technicians (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  full_name text not null,
  phone text not null,
  city text not null,
  jobs text[] not null default '{}',           -- plusieurs métiers possibles
  degree text,
  experience text,
  avatar_url text,
  response_time text,                            -- ex: "Répond en moins d'une heure" (auto-déclaré)
  available boolean not null default true,        -- "disponible maintenant"
  paused boolean not null default false,           -- profil masqué temporairement par le technicien
  id_verified boolean not null default false,      -- badge identité, activé par un admin
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  views_count integer not null default 0,
  contacts_count integer not null default 0,
  created_at timestamptz not null default now()
);

alter table technicians enable row level security;

create policy "Lecture publique des profils approuvés (+ son propre profil)"
  on technicians for select
  using (status = 'approved' or auth.uid() = user_id);

create policy "Un technicien crée son propre profil"
  on technicians for insert
  with check (auth.uid() = user_id);

create policy "Un technicien modifie son propre profil"
  on technicians for update
  using (auth.uid() = user_id or auth.uid() in (select user_id from admins));


-- ---------- ADMINS ----------
create table admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table admins enable row level security;
create policy "Un admin se voit lui-même"
  on admins for select using (auth.uid() = user_id);
-- Pas de policy insert : ajoute des admins toi-même via le SQL Editor, ex:
-- insert into admins (user_id) values ('UUID-DE-L-UTILISATEUR');


-- ---------- AVIS CLIENTS ----------
create table reviews (
  id uuid primary key default gen_random_uuid(),
  technician_id uuid not null references technicians(id) on delete cascade,
  client_name text not null,
  rating int not null check (rating between 1 and 5),
  comment text,
  created_at timestamptz not null default now()
);
alter table reviews enable row level security;
create policy "Lecture publique des avis" on reviews for select using (true);
create policy "Tout le monde peut laisser un avis" on reviews for insert with check (true);


-- ---------- PHOTOS DE RÉALISATIONS ----------
create table portfolio_photos (
  id uuid primary key default gen_random_uuid(),
  technician_id uuid not null references technicians(id) on delete cascade,
  url text not null,
  created_at timestamptz not null default now()
);
alter table portfolio_photos enable row level security;
create policy "Lecture publique du portfolio" on portfolio_photos for select using (true);
create policy "Le technicien ajoute ses propres photos"
  on portfolio_photos for insert
  with check (auth.uid() = (select user_id from technicians where id = technician_id));
create policy "Le technicien supprime ses propres photos"
  on portfolio_photos for delete
  using (auth.uid() = (select user_id from technicians where id = technician_id));


-- ---------- SIGNALEMENTS ----------
create table reports (
  id uuid primary key default gen_random_uuid(),
  technician_id uuid not null references technicians(id) on delete cascade,
  reason text not null,
  created_at timestamptz not null default now()
);
alter table reports enable row level security;
create policy "Tout le monde peut signaler" on reports for insert with check (true);
create policy "Seuls les admins lisent les signalements"
  on reports for select using (auth.uid() in (select user_id from admins));


-- ---------- DEMANDES D'INTERVENTION ----------
create table requests (
  id uuid primary key default gen_random_uuid(),
  technician_id uuid not null references technicians(id) on delete cascade,
  client_name text,
  client_phone text,
  description text not null,
  created_at timestamptz not null default now()
);
alter table requests enable row level security;
create policy "Tout le monde peut envoyer une demande" on requests for insert with check (true);
create policy "Le technicien voit ses demandes reçues"
  on requests for select
  using (auth.uid() = (select user_id from technicians where id = technician_id)
         or auth.uid() in (select user_id from admins));


-- ---------- DEMANDES DE PARTENARIAT ----------
create table partner_requests (
  id uuid primary key default gen_random_uuid(),
  company_name text not null,
  contact_name text not null,
  email text not null,
  message text,
  created_at timestamptz not null default now()
);
alter table partner_requests enable row level security;
create policy "Tout le monde peut soumettre" on partner_requests for insert with check (true);
create policy "Seuls les admins lisent" on partner_requests for select using (auth.uid() in (select user_id from admins));


-- ---------- STORAGE (photos avatar + portfolio) ----------
insert into storage.buckets (id, name, public) values ('technicien-photos', 'technicien-photos', true)
  on conflict (id) do nothing;

create policy "Lecture publique des photos"
  on storage.objects for select
  using (bucket_id = 'technicien-photos');

create policy "Upload par utilisateurs connectés"
  on storage.objects for insert
  with check (bucket_id = 'technicien-photos' and auth.role() = 'authenticated');

create policy "Suppression par le propriétaire"
  on storage.objects for delete
  using (bucket_id = 'technicien-photos' and auth.role() = 'authenticated');


-- ============================================================
-- MIGRATION — si tu avais déjà l'ancienne table "technicians"
-- (avec une colonne "job" au singulier), utilise ceci à la place
-- de "create table technicians" ci-dessus :
-- ============================================================
-- alter table technicians add column jobs text[] not null default '{}';
-- update technicians set jobs = array[job] where job is not null;
-- alter table technicians drop column job;
-- alter table technicians add column avatar_url text;
-- alter table technicians add column response_time text;
-- alter table technicians add column available boolean not null default true;
-- alter table technicians add column paused boolean not null default false;
-- alter table technicians add column id_verified boolean not null default false;
-- alter table technicians add column status text not null default 'approved' check (status in ('pending','approved','rejected'));
-- alter table technicians add column views_count integer not null default 0;
-- alter table technicians add column contacts_count integer not null default 0;
