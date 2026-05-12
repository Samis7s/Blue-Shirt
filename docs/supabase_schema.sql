-- Blue Shirt initial Supabase schema
-- Run in Supabase SQL editor after creating the project.

create extension if not exists "pgcrypto";

create type public.user_status as enum ('pending', 'approved', 'rejected', 'disabled');
create type public.profile_type as enum ('player', 'coach', 'referee', 'club_admin', 'visitor');
create type public.role_key as enum (
  'admin',
  'player',
  'coach',
  'referee',
  'club_admin',
  'visitor',
  'federation_editor',
  'club_editor'
);
create type public.scope_type as enum ('global', 'federation', 'club');
create type public.request_status as enum ('pending', 'approved', 'rejected');
create type public.document_visibility as enum ('private', 'public');
create type public.archive_entry_type as enum ('result', 'news', 'image', 'video');
create type public.competition_level as enum ('local', 'continental', 'international');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  email text not null,
  phone text,
  civil_id text,
  status public.user_status not null default 'pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.roles (
  key public.role_key primary key,
  label_ar text not null
);

insert into public.roles (key, label_ar) values
  ('admin', 'أدمن'),
  ('player', 'لاعب'),
  ('coach', 'مدرب'),
  ('referee', 'حكم'),
  ('club_admin', 'إداري'),
  ('visitor', 'زائر'),
  ('federation_editor', 'موظف اتحاد'),
  ('club_editor', 'موظف نادي')
on conflict do nothing;

create table public.federations (
  id text primary key,
  title text not null,
  category text,
  founded_year text,
  logo_path text,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.clubs (
  id text primary key,
  title text not null,
  category text,
  founded_year text not null default '1960',
  logo_path text,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.sports (
  id text primary key,
  title text not null,
  federation_id text references public.federations(id) on delete set null,
  created_at timestamptz not null default now()
);

create table public.federation_clubs (
  federation_id text not null references public.federations(id) on delete cascade,
  club_id text not null references public.clubs(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (federation_id, club_id)
);

create table public.role_assignments (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  role public.role_key not null,
  scope public.scope_type not null default 'global',
  federation_id text references public.federations(id) on delete cascade,
  club_id text references public.clubs(id) on delete cascade,
  created_at timestamptz not null default now(),
  check (
    (scope = 'global' and federation_id is null and club_id is null)
    or (scope = 'federation' and federation_id is not null and club_id is null)
    or (scope = 'club' and club_id is not null and federation_id is null)
  )
);

create table public.federation_content (
  federation_id text primary key references public.federations(id) on delete cascade,
  description text,
  membership_image_path text,
  website text,
  email text,
  phone text,
  fax text,
  address text,
  updated_by uuid references public.profiles(id) on delete set null,
  updated_at timestamptz not null default now()
);

create table public.club_content (
  club_id text primary key references public.clubs(id) on delete cascade,
  description text,
  membership_image_path text,
  website text,
  email text,
  phone text,
  fax text,
  address text,
  updated_by uuid references public.profiles(id) on delete set null,
  updated_at timestamptz not null default now()
);

create table public.social_links (
  id uuid primary key default gen_random_uuid(),
  owner_type text not null check (owner_type in ('federation', 'club')),
  federation_id text references public.federations(id) on delete cascade,
  club_id text references public.clubs(id) on delete cascade,
  platform text not null,
  enabled boolean not null default false,
  url text not null default '',
  updated_at timestamptz not null default now(),
  check (
    (owner_type = 'federation' and federation_id is not null and club_id is null)
    or (owner_type = 'club' and club_id is not null and federation_id is null)
  )
);

create table public.gallery_images (
  id uuid primary key default gen_random_uuid(),
  owner_type text not null check (owner_type in ('federation', 'club')),
  federation_id text references public.federations(id) on delete cascade,
  club_id text references public.clubs(id) on delete cascade,
  title text not null default '',
  storage_path text not null,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  check (
    (owner_type = 'federation' and federation_id is not null and club_id is null)
    or (owner_type = 'club' and club_id is not null and federation_id is null)
  )
);

create table public.registration_requests (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles(id) on delete cascade,
  requested_type public.profile_type not null,
  status public.request_status not null default 'pending',
  submitted_summary jsonb not null default '{}'::jsonb,
  reviewed_by uuid references public.profiles(id) on delete set null,
  reviewed_at timestamptz,
  review_note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.athlete_profiles (
  profile_id uuid primary key references public.profiles(id) on delete cascade,
  profile_type public.profile_type not null,
  full_name text not null,
  gender text,
  birth_date date,
  age_group text,
  is_minor boolean not null default false,
  nationality text,
  education text,
  workplace text,
  federation_id text references public.federations(id) on delete set null,
  club_id text references public.clubs(id) on delete set null,
  sport_type text,
  sport_job text,
  contact_info jsonb not null default '{}'::jsonb,
  extra_info jsonb not null default '{}'::jsonb,
  status public.user_status not null default 'pending',
  data_declaration_accepted boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.experience_entries (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.athlete_profiles(profile_id) on delete cascade,
  sport_name text,
  club_id text references public.clubs(id) on delete set null,
  from_year int,
  to_year int,
  notes text,
  sort_order int not null default 0
);

create table public.achievements (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.athlete_profiles(profile_id) on delete cascade,
  championship_name text not null,
  year int,
  award text,
  notes text,
  created_at timestamptz not null default now()
);

create table public.medical_records (
  profile_id uuid primary key references public.athlete_profiles(profile_id) on delete cascade,
  blood_type text,
  height_cm numeric,
  weight_value numeric,
  weight_unit text,
  has_allergy boolean not null default false,
  allergy_details text,
  has_chronic_disease boolean not null default false,
  chronic_disease_details text,
  had_surgery boolean not null default false,
  surgery_details text,
  had_injury boolean not null default false,
  injury_name text,
  injury_date date,
  had_doping_penalty boolean not null default false,
  doping_penalty_details text,
  updated_at timestamptz not null default now()
);

create table public.travel_documents (
  profile_id uuid primary key references public.athlete_profiles(profile_id) on delete cascade,
  passport_number text,
  passport_expiry date,
  policy_number text,
  policy_expiry date,
  travel_insurance_number text,
  travel_insurance_expiry date,
  visa_number text,
  visa_expiry date,
  updated_at timestamptz not null default now()
);

create table public.documents (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid references public.profiles(id) on delete cascade,
  owner_type text not null check (owner_type in ('profile', 'registration', 'federation', 'club', 'archive')),
  registration_request_id uuid references public.registration_requests(id) on delete cascade,
  federation_id text references public.federations(id) on delete cascade,
  club_id text references public.clubs(id) on delete cascade,
  document_type text not null,
  title text not null default '',
  storage_bucket text not null,
  storage_path text not null,
  mime_type text,
  visibility public.document_visibility not null default 'private',
  created_at timestamptz not null default now()
);

create table public.competitions (
  id uuid primary key default gen_random_uuid(),
  federation_id text references public.federations(id) on delete set null,
  sport_id text references public.sports(id) on delete set null,
  title text not null,
  level public.competition_level,
  season_year int,
  created_at timestamptz not null default now()
);

create table public.matches (
  id uuid primary key default gen_random_uuid(),
  competition_id uuid references public.competitions(id) on delete set null,
  match_date date not null,
  match_time time,
  stage text,
  venue text,
  status text not null default 'draft',
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.match_teams (
  id uuid primary key default gen_random_uuid(),
  match_id uuid not null references public.matches(id) on delete cascade,
  club_id text references public.clubs(id) on delete set null,
  team_name text,
  score int,
  side text,
  unique (match_id, side)
);

create table public.match_officials (
  id uuid primary key default gen_random_uuid(),
  match_id uuid not null references public.matches(id) on delete cascade,
  profile_id uuid references public.athlete_profiles(profile_id) on delete set null,
  role text not null
);

create table public.sports_archive_entries (
  id uuid primary key default gen_random_uuid(),
  entry_type public.archive_entry_type not null,
  owner_type text not null check (owner_type in ('federation', 'club')),
  federation_id text references public.federations(id) on delete set null,
  club_id text references public.clubs(id) on delete set null,
  sport_id text references public.sports(id) on delete set null,
  match_id uuid references public.matches(id) on delete set null,
  title text,
  body text,
  media_document_id uuid references public.documents(id) on delete set null,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  check (
    (owner_type = 'federation' and federation_id is not null and club_id is null)
    or (owner_type = 'club' and club_id is not null and federation_id is null)
  )
);

create index idx_role_assignments_profile on public.role_assignments(profile_id);
create index idx_role_assignments_federation on public.role_assignments(federation_id);
create index idx_role_assignments_club on public.role_assignments(club_id);
create unique index uniq_social_links_federation
  on public.social_links(federation_id, platform)
  where owner_type = 'federation';
create unique index uniq_social_links_club
  on public.social_links(club_id, platform)
  where owner_type = 'club';
create unique index uniq_role_assignments_global
  on public.role_assignments(profile_id, role)
  where scope = 'global';
create unique index uniq_role_assignments_federation
  on public.role_assignments(profile_id, role, federation_id)
  where scope = 'federation';
create unique index uniq_role_assignments_club
  on public.role_assignments(profile_id, role, club_id)
  where scope = 'club';
create index idx_registration_requests_status on public.registration_requests(status, created_at desc);
create index idx_athlete_profiles_federation on public.athlete_profiles(federation_id);
create index idx_athlete_profiles_club on public.athlete_profiles(club_id);
create index idx_documents_profile on public.documents(profile_id);
create index idx_matches_competition_date on public.matches(competition_id, match_date desc);
create index idx_archive_owner on public.sports_archive_entries(owner_type, federation_id, club_id, created_at desc);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger set_profiles_updated_at before update on public.profiles
for each row execute function public.set_updated_at();
create trigger set_federations_updated_at before update on public.federations
for each row execute function public.set_updated_at();
create trigger set_clubs_updated_at before update on public.clubs
for each row execute function public.set_updated_at();
create trigger set_federation_content_updated_at before update on public.federation_content
for each row execute function public.set_updated_at();
create trigger set_club_content_updated_at before update on public.club_content
for each row execute function public.set_updated_at();
create trigger set_social_links_updated_at before update on public.social_links
for each row execute function public.set_updated_at();
create trigger set_registration_requests_updated_at before update on public.registration_requests
for each row execute function public.set_updated_at();
create trigger set_athlete_profiles_updated_at before update on public.athlete_profiles
for each row execute function public.set_updated_at();
create trigger set_medical_records_updated_at before update on public.medical_records
for each row execute function public.set_updated_at();
create trigger set_travel_documents_updated_at before update on public.travel_documents
for each row execute function public.set_updated_at();
create trigger set_matches_updated_at before update on public.matches
for each row execute function public.set_updated_at();

alter table public.profiles enable row level security;
alter table public.role_assignments enable row level security;
alter table public.federations enable row level security;
alter table public.clubs enable row level security;
alter table public.sports enable row level security;
alter table public.federation_clubs enable row level security;
alter table public.federation_content enable row level security;
alter table public.club_content enable row level security;
alter table public.social_links enable row level security;
alter table public.gallery_images enable row level security;
alter table public.registration_requests enable row level security;
alter table public.athlete_profiles enable row level security;
alter table public.experience_entries enable row level security;
alter table public.achievements enable row level security;
alter table public.medical_records enable row level security;
alter table public.travel_documents enable row level security;
alter table public.documents enable row level security;
alter table public.competitions enable row level security;
alter table public.matches enable row level security;
alter table public.match_teams enable row level security;
alter table public.match_officials enable row level security;
alter table public.sports_archive_entries enable row level security;

-- Helper functions for RLS.
create or replace function public.has_role(target_role public.role_key)
returns boolean
language sql
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.role_assignments
    where profile_id = auth.uid()
      and role = target_role
  );
$$;

create or replace function public.is_admin()
returns boolean
language sql
security definer
set search_path = public
as $$
  select public.has_role('admin');
$$;

create or replace function public.can_edit_federation(target_federation_id text)
returns boolean
language sql
security definer
set search_path = public
as $$
  select public.is_admin() or exists (
    select 1
    from public.role_assignments
    where profile_id = auth.uid()
      and role = 'federation_editor'
      and scope = 'federation'
      and federation_id = target_federation_id
  );
$$;

create or replace function public.can_edit_club(target_club_id text)
returns boolean
language sql
security definer
set search_path = public
as $$
  select public.is_admin() or exists (
    select 1
    from public.role_assignments
    where profile_id = auth.uid()
      and role = 'club_editor'
      and scope = 'club'
      and club_id = target_club_id
  );
$$;

create or replace function public.can_edit_match(target_match_id uuid)
returns boolean
language sql
security definer
set search_path = public
as $$
  select public.is_admin() or exists (
    select 1
    from public.matches m
    left join public.competitions c on c.id = m.competition_id
    where m.id = target_match_id
      and (
        m.created_by = auth.uid()
        or (c.federation_id is not null and public.can_edit_federation(c.federation_id))
      )
  );
$$;

create or replace function public.registration_stats()
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  select jsonb_build_object(
    'players', count(*) filter (where profile_type = 'player' and status = 'approved'),
    'coaches', count(*) filter (where profile_type = 'coach' and status = 'approved'),
    'referees', count(*) filter (where profile_type = 'referee' and status = 'approved'),
    'clubAdmins', count(*) filter (where profile_type = 'club_admin' and status = 'approved'),
    'visitors', count(*) filter (where profile_type = 'visitor' and status = 'approved')
  )
  from public.athlete_profiles;
$$;

grant execute on function public.registration_stats() to anon, authenticated;

-- Baseline RLS policies. We will tighten and expand these while migrating screens.
create policy "public read federations" on public.federations for select using (true);
create policy "public read clubs" on public.clubs for select using (true);
create policy "public read sports" on public.sports for select using (true);
create policy "public read federation clubs" on public.federation_clubs for select using (true);
create policy "public read federation content" on public.federation_content for select using (true);
create policy "public read club content" on public.club_content for select using (true);
create policy "public read social links" on public.social_links for select using (true);
create policy "public read gallery images" on public.gallery_images for select using (true);

create policy "profiles self read" on public.profiles for select using (id = auth.uid() or public.is_admin());
create policy "profiles self update" on public.profiles for update using (id = auth.uid() or public.is_admin());
create policy "profiles self insert" on public.profiles for insert with check (id = auth.uid() or public.is_admin());

create policy "admin manage role assignments" on public.role_assignments for all using (public.is_admin()) with check (public.is_admin());
create policy "role assignments self read" on public.role_assignments for select
using (profile_id = auth.uid() or public.is_admin());

create policy "edit federation content" on public.federation_content for all
using (public.can_edit_federation(federation_id))
with check (public.can_edit_federation(federation_id));

create policy "edit club content" on public.club_content for all
using (public.can_edit_club(club_id))
with check (public.can_edit_club(club_id));

create policy "edit social links" on public.social_links for all
using (
  public.is_admin()
  or (owner_type = 'federation' and public.can_edit_federation(federation_id))
  or (owner_type = 'club' and public.can_edit_club(club_id))
)
with check (
  public.is_admin()
  or (owner_type = 'federation' and public.can_edit_federation(federation_id))
  or (owner_type = 'club' and public.can_edit_club(club_id))
);

create policy "edit gallery images" on public.gallery_images for all
using (
  public.is_admin()
  or (owner_type = 'federation' and public.can_edit_federation(federation_id))
  or (owner_type = 'club' and public.can_edit_club(club_id))
)
with check (
  public.is_admin()
  or (owner_type = 'federation' and public.can_edit_federation(federation_id))
  or (owner_type = 'club' and public.can_edit_club(club_id))
);

create policy "registration self or admin read" on public.registration_requests for select
using (profile_id = auth.uid() or public.is_admin());
create policy "registration self insert" on public.registration_requests for insert
with check (profile_id = auth.uid());
create policy "registration admin update" on public.registration_requests for update
using (public.is_admin())
with check (public.is_admin());

create policy "athlete self or admin read" on public.athlete_profiles for select
using (profile_id = auth.uid() or public.is_admin());
create policy "athlete self insert" on public.athlete_profiles for insert
with check (profile_id = auth.uid() or public.is_admin());
create policy "athlete self safe update" on public.athlete_profiles for update
using (profile_id = auth.uid() or public.is_admin());

create policy "experience owner or admin read" on public.experience_entries for select
using (profile_id = auth.uid() or public.is_admin());
create policy "experience owner manage" on public.experience_entries for all
using (profile_id = auth.uid() or public.is_admin())
with check (profile_id = auth.uid() or public.is_admin());

create policy "achievements owner or admin read" on public.achievements for select
using (profile_id = auth.uid() or public.is_admin());
create policy "achievements owner manage" on public.achievements for all
using (profile_id = auth.uid() or public.is_admin())
with check (profile_id = auth.uid() or public.is_admin());

create policy "medical owner or admin read" on public.medical_records for select
using (profile_id = auth.uid() or public.is_admin());
create policy "medical owner manage" on public.medical_records for all
using (profile_id = auth.uid() or public.is_admin())
with check (profile_id = auth.uid() or public.is_admin());

create policy "travel owner or admin read" on public.travel_documents for select
using (profile_id = auth.uid() or public.is_admin());
create policy "travel owner manage" on public.travel_documents for all
using (profile_id = auth.uid() or public.is_admin())
with check (profile_id = auth.uid() or public.is_admin());

create policy "documents owner or admin read" on public.documents for select
using (
  visibility = 'public'
  or profile_id = auth.uid()
  or public.is_admin()
  or (federation_id is not null and public.can_edit_federation(federation_id))
  or (club_id is not null and public.can_edit_club(club_id))
);

create policy "public read competitions" on public.competitions for select using (true);
create policy "public read matches" on public.matches for select using (true);
create policy "public read match teams" on public.match_teams for select using (true);
create policy "public read match officials" on public.match_officials for select using (true);
create policy "public read archive entries" on public.sports_archive_entries for select using (true);

create policy "competitions scoped editors manage" on public.competitions for all
using (public.is_admin() or (federation_id is not null and public.can_edit_federation(federation_id)))
with check (public.is_admin() or (federation_id is not null and public.can_edit_federation(federation_id)));

create policy "matches scoped editors manage" on public.matches for all
using (public.can_edit_match(id))
with check (
  public.is_admin()
  or created_by = auth.uid()
  or exists (
    select 1
    from public.competitions c
    where c.id = competition_id
      and c.federation_id is not null
      and public.can_edit_federation(c.federation_id)
  )
);

create policy "match teams scoped editors manage" on public.match_teams for all
using (public.can_edit_match(match_id))
with check (public.can_edit_match(match_id));

create policy "match officials scoped editors manage" on public.match_officials for all
using (public.can_edit_match(match_id))
with check (public.can_edit_match(match_id));

create policy "archive federation editors manage" on public.sports_archive_entries for all
using (
  public.is_admin()
  or (federation_id is not null and public.can_edit_federation(federation_id))
  or (club_id is not null and public.can_edit_club(club_id))
)
with check (
  public.is_admin()
  or (federation_id is not null and public.can_edit_federation(federation_id))
  or (club_id is not null and public.can_edit_club(club_id))
);
create policy "documents owner insert" on public.documents for insert
with check (
  profile_id = auth.uid()
  or public.is_admin()
  or (federation_id is not null and public.can_edit_federation(federation_id))
  or (club_id is not null and public.can_edit_club(club_id))
);
