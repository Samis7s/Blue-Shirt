-- Storage policies for Blue Shirt Supabase buckets.

drop policy if exists "user documents owner upload" on storage.objects;
drop policy if exists "user documents owner read" on storage.objects;
drop policy if exists "user documents owner update" on storage.objects;
drop policy if exists "organization media public read" on storage.objects;
drop policy if exists "organization media scoped upload" on storage.objects;
drop policy if exists "organization media scoped update" on storage.objects;
drop policy if exists "organization media scoped delete" on storage.objects;

create policy "user documents owner upload" on storage.objects
for insert to authenticated
with check (
  bucket_id = 'user-documents'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create policy "user documents owner read" on storage.objects
for select to authenticated
using (
  bucket_id = 'user-documents'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create policy "user documents owner update" on storage.objects
for update to authenticated
using (
  bucket_id = 'user-documents'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'user-documents'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create policy "organization media public read" on storage.objects
for select
using (bucket_id = 'organization-media');

create policy "organization media scoped upload" on storage.objects
for insert to authenticated
with check (
  bucket_id = 'organization-media'
  and (
    ((storage.foldername(name))[1] = 'federations'
      and public.can_edit_federation((storage.foldername(name))[2]))
    or ((storage.foldername(name))[1] = 'clubs'
      and public.can_edit_club((storage.foldername(name))[2]))
  )
);

create policy "organization media scoped update" on storage.objects
for update to authenticated
using (
  bucket_id = 'organization-media'
  and (
    ((storage.foldername(name))[1] = 'federations'
      and public.can_edit_federation((storage.foldername(name))[2]))
    or ((storage.foldername(name))[1] = 'clubs'
      and public.can_edit_club((storage.foldername(name))[2]))
  )
)
with check (
  bucket_id = 'organization-media'
  and (
    ((storage.foldername(name))[1] = 'federations'
      and public.can_edit_federation((storage.foldername(name))[2]))
    or ((storage.foldername(name))[1] = 'clubs'
      and public.can_edit_club((storage.foldername(name))[2]))
  )
);

create policy "organization media scoped delete" on storage.objects
for delete to authenticated
using (
  bucket_id = 'organization-media'
  and (
    ((storage.foldername(name))[1] = 'federations'
      and public.can_edit_federation((storage.foldername(name))[2]))
    or ((storage.foldername(name))[1] = 'clubs'
      and public.can_edit_club((storage.foldername(name))[2]))
  )
);
