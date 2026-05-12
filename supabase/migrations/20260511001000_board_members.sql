create table if not exists public.board_members (
  id uuid primary key default gen_random_uuid(),
  owner_type text not null check (owner_type in ('federation', 'club')),
  federation_id text references public.federations(id) on delete cascade,
  club_id text references public.clubs(id) on delete cascade,
  position text not null,
  member_name text not null,
  sort_order int not null default 0,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (
    (owner_type = 'federation' and federation_id is not null and club_id is null)
    or (owner_type = 'club' and club_id is not null and federation_id is null)
  )
);

create index if not exists idx_board_members_federation
  on public.board_members(federation_id, sort_order);

create index if not exists idx_board_members_club
  on public.board_members(club_id, sort_order);

alter table public.board_members enable row level security;

drop policy if exists "public read board members" on public.board_members;
create policy "public read board members" on public.board_members
for select using (true);

drop policy if exists "edit board members" on public.board_members;
create policy "edit board members" on public.board_members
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
