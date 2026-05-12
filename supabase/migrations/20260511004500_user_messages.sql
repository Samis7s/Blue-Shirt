create table if not exists public.user_messages (
  id uuid primary key default gen_random_uuid(),
  recipient_id uuid not null references public.profiles(id) on delete cascade,
  sender_id uuid references public.profiles(id) on delete set null,
  title text not null,
  body text not null,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists idx_user_messages_recipient
  on public.user_messages(recipient_id, read_at, created_at desc);

alter table public.user_messages enable row level security;

drop policy if exists "message recipient read" on public.user_messages;
create policy "message recipient read" on public.user_messages
for select using (recipient_id = auth.uid() or public.is_admin());

drop policy if exists "message recipient mark read" on public.user_messages;
create policy "message recipient mark read" on public.user_messages
for update
using (recipient_id = auth.uid())
with check (recipient_id = auth.uid());

create or replace function public.can_send_user_message(target_profile_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select public.is_admin()
    or exists (
      select 1
      from public.athlete_profiles ap
      join public.role_assignments ra on ra.profile_id = auth.uid()
      where ap.profile_id = target_profile_id
        and ap.status = 'approved'
        and (
          (
            ra.role = 'federation_editor'
            and ra.scope = 'federation'
            and ra.federation_id is not null
            and ra.federation_id = ap.federation_id
          )
          or (
            ra.role = 'club_editor'
            and ra.scope = 'club'
            and ra.club_id is not null
            and ra.club_id = ap.club_id
          )
        )
    );
$$;

create or replace function public.search_message_recipients(search_text text)
returns table (
  profile_id uuid,
  full_name text,
  profile_type public.profile_type,
  email text,
  federation_title text,
  club_title text
)
language sql
stable
security definer
set search_path = public
as $$
  select
    ap.profile_id,
    ap.full_name,
    ap.profile_type,
    p.email,
    f.title as federation_title,
    c.title as club_title
  from public.athlete_profiles ap
  join public.profiles p on p.id = ap.profile_id
  left join public.federations f on f.id = ap.federation_id
  left join public.clubs c on c.id = ap.club_id
  where ap.status = 'approved'
    and ap.profile_type in ('player', 'coach', 'referee', 'club_admin')
    and public.can_send_user_message(ap.profile_id)
    and (
      length(trim(coalesce(search_text, ''))) < 2
      or ap.full_name ilike '%' || trim(search_text) || '%'
      or p.email ilike '%' || trim(search_text) || '%'
      or f.title ilike '%' || trim(search_text) || '%'
      or c.title ilike '%' || trim(search_text) || '%'
    )
  order by ap.full_name
  limit 30;
$$;

create or replace function public.send_user_message(
  target_profile_id uuid,
  message_title text,
  message_body text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  new_id uuid;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated';
  end if;

  if not public.can_send_user_message(target_profile_id) then
    raise exception 'not_allowed';
  end if;

  if length(trim(coalesce(message_title, ''))) = 0
    or length(trim(coalesce(message_body, ''))) = 0 then
    raise exception 'missing_message_content';
  end if;

  insert into public.user_messages (recipient_id, sender_id, title, body)
  values (target_profile_id, auth.uid(), trim(message_title), trim(message_body))
  returning id into new_id;

  return new_id;
end;
$$;

grant execute on function public.can_send_user_message(uuid) to authenticated;
grant execute on function public.search_message_recipients(text) to authenticated;
grant execute on function public.send_user_message(uuid, text, text) to authenticated;
