create table if not exists public.committees (
  id text primary key,
  title text not null,
  subtitle text default '',
  logo_asset text default '',
  created_at timestamptz not null default now()
);

insert into public.committees (id, title, subtitle, logo_asset)
values
  ('olympic_committee', 'اللجنة الأولمبية الكويتية', 'الرياضة تجمعنا', 'assets/home_boxes/olympic.webp'),
  ('paralympic_committee', 'اللجنة البارالمبية الكويتية', 'طموح بلا حدود', 'assets/home_boxes/paralympic.webp')
on conflict (id) do update
set title = excluded.title,
    subtitle = excluded.subtitle,
    logo_asset = excluded.logo_asset;

create table if not exists public.committee_pages (
  id text primary key,
  parent_committee_id text not null references public.committees(id) on delete cascade,
  internal_id text,
  title text not null,
  is_public boolean not null default false,
  created_at timestamptz not null default now(),
  unique (parent_committee_id, internal_id)
);

insert into public.committee_pages (
  id,
  parent_committee_id,
  internal_id,
  title,
  is_public
)
select
  c.id || '__public',
  c.id,
  null,
  c.title,
  true
from public.committees c
union all
select
  c.id || '__' || internal.id,
  c.id,
  internal.id,
  internal.title,
  false
from public.committees c
cross join (
  values
    ('muay_thai', 'اللجنة الكويتية للمواي تاي'),
    ('wushu_kung_fu', 'اللجنة الكويتية للوشو كونغ فو'),
    ('kickboxing', 'اللجنة الكويتية للكيك بوكسينغ'),
    ('jiujitsu', 'اللجنة الكويتية للوججيتسو'),
    ('speed_ball', 'اللجنة الكويتية لكرة السرعة'),
    ('wrestling', 'اللجنة الكويتية للمصارعة'),
    ('polo', 'اللجنة الكويتية للبوليو'),
    ('free_jump', 'اللجنة الكويتية للقفز الحر'),
    ('powerlifting', 'اللجنة الكويتية للقوة البدنية'),
    ('wing_chun', 'اللجنة الكويتية للوينغ تشون'),
    ('equestrian_endurance', 'اللجنة الكويتية لرياضة تخطي الحواجز وقدرة التحمل'),
    ('esports', 'اللجنة الكويتية للألعاب الإلكترونية'),
    ('kurash', 'اللجنة الكويتية للكوراش'),
    ('throwing_self_defense', 'اللجنة الكويتية لقوة الرمي والدفاع عن النفس'),
    ('american_football', 'اللجنة الكويتية لكرة القدم الأمريكية'),
    ('dodgeball', 'اللجنة الكويتية للدج بول'),
    ('teqball', 'اللجنة الكويتية للتكبول'),
    ('rc_cars', 'اللجنة الكويتية للسيارات اللاسلكية'),
    ('kyokushin_traditional_karate', 'اللجنة الكويتية للكيكوشن كاراتيه والكاراتيه الموحد والتقليدي'),
    ('shidokan', 'اللجنة الكويتية للشيدوكان'),
    ('billiards_snooker', 'اللجنة الكويتية للبلياردو والسنوكر'),
    ('kiteboarding', 'اللجنة الكويتية لكايت بوردينغ'),
    ('climbing', 'اللجنة الكويتية للتسلق'),
    ('air_walking', 'اللجنة الكويتية لرياضة هواء المشي'),
    ('baby_foot', 'اللجنة الكويتية للبيبي فوت'),
    ('small_goal', 'اللجنة الكويتية للهدف الصغير'),
    ('falconers', 'لجنة الصقارين الكويتية'),
    ('bodybuilding', 'اللجنة الكويتية لكمال الأجسام')
) as internal(id, title)
on conflict (id) do update
set parent_committee_id = excluded.parent_committee_id,
    internal_id = excluded.internal_id,
    title = excluded.title,
    is_public = excluded.is_public;

alter table public.role_assignments
  add column if not exists committee_id text;

alter table public.board_members
  add column if not exists committee_id text;

alter table public.organization_achievements
  add column if not exists committee_id text;

alter table public.organization_documents
  add column if not exists committee_id text;

alter table public.gallery_images
  add column if not exists committee_id text;

alter table public.social_links
  add column if not exists committee_id text;

do $$
declare
  constraint_name text;
begin
  for constraint_name in
    select conname
    from pg_constraint
    where conrelid = 'public.role_assignments'::regclass
      and contype = 'f'
      and pg_get_constraintdef(oid) like '%committee_id%'
  loop
    execute format('alter table public.role_assignments drop constraint if exists %I', constraint_name);
  end loop;

  for constraint_name in
    select conname
    from pg_constraint
    where conrelid = 'public.board_members'::regclass
      and contype in ('f', 'c')
      and (
        pg_get_constraintdef(oid) like '%committee_id%'
        or pg_get_constraintdef(oid) like '%owner_type%'
      )
  loop
    execute format('alter table public.board_members drop constraint if exists %I', constraint_name);
  end loop;

  for constraint_name in
    select conname
    from pg_constraint
    where conrelid = 'public.organization_achievements'::regclass
      and contype in ('f', 'c')
      and (
        pg_get_constraintdef(oid) like '%committee_id%'
        or pg_get_constraintdef(oid) like '%owner_type%'
      )
  loop
    execute format('alter table public.organization_achievements drop constraint if exists %I', constraint_name);
  end loop;

  for constraint_name in
    select conname
    from pg_constraint
    where conrelid = 'public.organization_documents'::regclass
      and contype in ('f', 'c')
      and (
        pg_get_constraintdef(oid) like '%committee_id%'
        or pg_get_constraintdef(oid) like '%owner_type%'
      )
  loop
    execute format('alter table public.organization_documents drop constraint if exists %I', constraint_name);
  end loop;

  for constraint_name in
    select conname
    from pg_constraint
    where conrelid = 'public.gallery_images'::regclass
      and contype = 'f'
      and pg_get_constraintdef(oid) like '%committee_id%'
  loop
    execute format('alter table public.gallery_images drop constraint if exists %I', constraint_name);
  end loop;

  for constraint_name in
    select conname
    from pg_constraint
    where conrelid = 'public.social_links'::regclass
      and contype = 'f'
      and pg_get_constraintdef(oid) like '%committee_id%'
  loop
    execute format('alter table public.social_links drop constraint if exists %I', constraint_name);
  end loop;
end $$;

update public.role_assignments
set committee_id = committee_id || '__public'
where committee_id in (select id from public.committees);

update public.board_members
set committee_id = committee_id || '__public'
where committee_id in (select id from public.committees);

update public.organization_achievements
set committee_id = committee_id || '__public'
where committee_id in (select id from public.committees);

update public.organization_documents
set committee_id = committee_id || '__public'
where committee_id in (select id from public.committees);

update public.gallery_images
set committee_id = committee_id || '__public'
where committee_id in (select id from public.committees);

update public.social_links
set committee_id = committee_id || '__public'
where committee_id in (select id from public.committees);

alter table public.role_assignments
  add constraint role_assignments_committee_page_fk
  foreign key (committee_id) references public.committee_pages(id) on delete cascade;

alter table public.board_members
  add constraint board_members_committee_page_fk
  foreign key (committee_id) references public.committee_pages(id) on delete cascade;

alter table public.organization_achievements
  add constraint organization_achievements_committee_page_fk
  foreign key (committee_id) references public.committee_pages(id) on delete cascade;

alter table public.organization_documents
  add constraint organization_documents_committee_page_fk
  foreign key (committee_id) references public.committee_pages(id) on delete cascade;

alter table public.gallery_images
  add constraint gallery_images_committee_page_fk
  foreign key (committee_id) references public.committee_pages(id) on delete cascade;

alter table public.social_links
  add constraint social_links_committee_page_fk
  foreign key (committee_id) references public.committee_pages(id) on delete cascade;

create or replace function public.can_edit_committee(target_committee_id text)
returns boolean
language sql
stable
as $$
  select public.is_admin()
    or exists (
      select 1
      from public.role_assignments ra
      where ra.profile_id = auth.uid()
        and ra.role = 'committee_editor'
        and ra.scope = 'committee'
        and ra.committee_id = target_committee_id
    );
$$;

alter table public.board_members
  add constraint board_members_owner_check
  check (
    (owner_type = 'federation' and federation_id is not null and club_id is null and committee_id is null)
    or (owner_type = 'club' and club_id is not null and federation_id is null and committee_id is null)
    or (owner_type = 'committee' and committee_id is not null and federation_id is null and club_id is null)
  );

alter table public.organization_achievements
  add constraint organization_achievements_owner_check
  check (
    (owner_type = 'federation' and federation_id is not null and club_id is null and committee_id is null)
    or (owner_type = 'club' and club_id is not null and federation_id is null and committee_id is null)
    or (owner_type = 'committee' and committee_id is not null and federation_id is null and club_id is null)
  );

alter table public.organization_documents
  add constraint organization_documents_owner_check
  check (
    (owner_type = 'federation' and federation_id is not null and club_id is null and committee_id is null)
    or (owner_type = 'club' and club_id is not null and federation_id is null and committee_id is null)
    or (owner_type = 'committee' and committee_id is not null and federation_id is null and club_id is null)
  );

create table if not exists public.committee_content (
  committee_id text primary key,
  description text default '',
  membership_image_path text,
  website text default '',
  email text default '',
  phone text default '',
  fax text default '',
  address text default '',
  heroes jsonb not null default '[]'::jsonb,
  updated_by uuid references public.profiles(id) on delete set null,
  updated_at timestamptz not null default now()
);

do $$
declare
  constraint_name text;
begin
  for constraint_name in
    select conname
    from pg_constraint
    where conrelid = 'public.committee_content'::regclass
      and contype = 'f'
      and pg_get_constraintdef(oid) like '%committee_id%'
  loop
    execute format('alter table public.committee_content drop constraint if exists %I', constraint_name);
  end loop;
end $$;

update public.committee_content
set committee_id = committee_id || '__public'
where committee_id in (select id from public.committees);

alter table public.committee_content
  add constraint committee_content_page_fk
  foreign key (committee_id) references public.committee_pages(id) on delete cascade;

alter table public.committees enable row level security;
alter table public.committee_pages enable row level security;
alter table public.committee_content enable row level security;

drop policy if exists "public read committees" on public.committees;
create policy "public read committees" on public.committees
for select using (true);

drop policy if exists "public read committee pages" on public.committee_pages;
create policy "public read committee pages" on public.committee_pages
for select using (true);

drop policy if exists "public read committee content" on public.committee_content;
create policy "public read committee content" on public.committee_content
for select using (true);

drop policy if exists "edit committee content" on public.committee_content;
create policy "edit committee content" on public.committee_content
for all using (public.can_edit_committee(committee_id))
with check (public.can_edit_committee(committee_id));

drop policy if exists "edit board members" on public.board_members;
create policy "edit board members" on public.board_members
for all
using (
  public.is_admin()
  or (owner_type = 'federation' and public.can_edit_federation(federation_id))
  or (owner_type = 'club' and public.can_edit_club(club_id))
  or (owner_type = 'committee' and public.can_edit_committee(committee_id))
)
with check (
  public.is_admin()
  or (owner_type = 'federation' and public.can_edit_federation(federation_id))
  or (owner_type = 'club' and public.can_edit_club(club_id))
  or (owner_type = 'committee' and public.can_edit_committee(committee_id))
);

drop policy if exists "edit organization achievements" on public.organization_achievements;
create policy "edit organization achievements" on public.organization_achievements
for all
using (
  public.is_admin()
  or (owner_type = 'federation' and public.can_edit_federation(federation_id))
  or (owner_type = 'club' and public.can_edit_club(club_id))
  or (owner_type = 'committee' and public.can_edit_committee(committee_id))
)
with check (
  public.is_admin()
  or (owner_type = 'federation' and public.can_edit_federation(federation_id))
  or (owner_type = 'club' and public.can_edit_club(club_id))
  or (owner_type = 'committee' and public.can_edit_committee(committee_id))
);

drop policy if exists "edit organization documents" on public.organization_documents;
create policy "edit organization documents" on public.organization_documents
for all
using (
  public.is_admin()
  or (owner_type = 'federation' and public.can_edit_federation(federation_id))
  or (owner_type = 'club' and public.can_edit_club(club_id))
  or (owner_type = 'committee' and public.can_edit_committee(committee_id))
)
with check (
  public.is_admin()
  or (owner_type = 'federation' and public.can_edit_federation(federation_id))
  or (owner_type = 'club' and public.can_edit_club(club_id))
  or (owner_type = 'committee' and public.can_edit_committee(committee_id))
);
