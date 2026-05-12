create or replace function public.search_public_profiles(search_text text)
returns table (
  profile_id uuid,
  profile_type public.profile_type,
  full_name text,
  sport_type text,
  sport_job text,
  extra_info jsonb,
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
    ap.profile_type,
    ap.full_name,
    ap.sport_type,
    ap.sport_job,
    ap.extra_info,
    f.title as federation_title,
    c.title as club_title
  from public.athlete_profiles ap
  left join public.federations f on f.id = ap.federation_id
  left join public.clubs c on c.id = ap.club_id
  where ap.status = 'approved'
    and ap.profile_type in ('player', 'coach', 'referee')
    and length(trim(coalesce(search_text, ''))) >= 2
    and (
      ap.full_name ilike '%' || trim(search_text) || '%'
      or ap.sport_type ilike '%' || trim(search_text) || '%'
      or ap.sport_job ilike '%' || trim(search_text) || '%'
      or f.title ilike '%' || trim(search_text) || '%'
      or c.title ilike '%' || trim(search_text) || '%'
    )
  order by ap.full_name
  limit 12;
$$;

create or replace function public.get_public_profile(target_profile_id uuid)
returns table (
  profile_id uuid,
  profile_type public.profile_type,
  full_name text,
  gender text,
  birth_date date,
  nationality text,
  sport_type text,
  sport_job text,
  extra_info jsonb,
  federation_title text,
  club_title text,
  achievements jsonb
)
language sql
stable
security definer
set search_path = public
as $$
  select
    ap.profile_id,
    ap.profile_type,
    ap.full_name,
    ap.gender,
    ap.birth_date,
    ap.nationality,
    ap.sport_type,
    ap.sport_job,
    ap.extra_info,
    f.title as federation_title,
    c.title as club_title,
    coalesce(
      jsonb_agg(
        jsonb_build_object(
          'championship_name', a.championship_name,
          'year', a.year,
          'award', a.award,
          'notes', a.notes
        )
        order by a.year desc nulls last, a.created_at desc
      ) filter (where a.id is not null),
      '[]'::jsonb
    ) as achievements
  from public.athlete_profiles ap
  left join public.federations f on f.id = ap.federation_id
  left join public.clubs c on c.id = ap.club_id
  left join public.achievements a on a.profile_id = ap.profile_id
  where ap.profile_id = target_profile_id
    and ap.status = 'approved'
    and ap.profile_type in ('player', 'coach', 'referee')
  group by
    ap.profile_id,
    ap.profile_type,
    ap.full_name,
    ap.gender,
    ap.birth_date,
    ap.nationality,
    ap.sport_type,
    ap.sport_job,
    ap.extra_info,
    f.title,
    c.title
  limit 1;
$$;

grant execute on function public.search_public_profiles(text) to anon, authenticated;
grant execute on function public.get_public_profile(uuid) to anon, authenticated;
