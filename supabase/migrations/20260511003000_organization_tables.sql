create table if not exists public.organization_achievements (
  id uuid primary key default gen_random_uuid(),
  owner_type text not null check (owner_type in ('federation', 'club')),
  federation_id text references public.federations(id) on delete cascade,
  club_id text references public.clubs(id) on delete cascade,
  year text not null,
  achievement text not null,
  sort_order int not null default 0,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (
    (owner_type = 'federation' and federation_id is not null and club_id is null)
    or (owner_type = 'club' and club_id is not null and federation_id is null)
  )
);

create table if not exists public.organization_documents (
  id uuid primary key default gen_random_uuid(),
  owner_type text not null check (owner_type in ('federation', 'club')),
  federation_id text references public.federations(id) on delete cascade,
  club_id text references public.clubs(id) on delete cascade,
  title text not null,
  pdf_url text not null,
  sort_order int not null default 0,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (
    (owner_type = 'federation' and federation_id is not null and club_id is null)
    or (owner_type = 'club' and club_id is not null and federation_id is null)
  )
);

create index if not exists idx_organization_achievements_federation
  on public.organization_achievements(federation_id, sort_order, created_at);
create index if not exists idx_organization_achievements_club
  on public.organization_achievements(club_id, sort_order, created_at);
create index if not exists idx_organization_documents_federation
  on public.organization_documents(federation_id, sort_order, created_at);
create index if not exists idx_organization_documents_club
  on public.organization_documents(club_id, sort_order, created_at);

alter table public.organization_achievements enable row level security;
alter table public.organization_documents enable row level security;

drop policy if exists "public read organization achievements" on public.organization_achievements;
create policy "public read organization achievements" on public.organization_achievements
for select using (true);

drop policy if exists "edit organization achievements" on public.organization_achievements;
create policy "edit organization achievements" on public.organization_achievements
for all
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

drop policy if exists "public read organization documents" on public.organization_documents;
create policy "public read organization documents" on public.organization_documents
for select using (true);

drop policy if exists "edit organization documents" on public.organization_documents;
create policy "edit organization documents" on public.organization_documents
for all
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
