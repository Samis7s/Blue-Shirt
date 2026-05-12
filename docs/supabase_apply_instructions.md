# Supabase Apply Instructions

## What is already configured

Flutter is configured with:

- Project URL: `https://fudofaeumfzwrndbppap.supabase.co`
- Publishable key: used by the app client only.

The app must use the project root URL, not the REST endpoint URL. In other words:

- Correct: `https://fudofaeumfzwrndbppap.supabase.co`
- Not for Flutter init: `https://fudofaeumfzwrndbppap.supabase.co/rest/v1/`

## What still requires Supabase owner/admin access

The publishable key cannot create tables, policies, or storage buckets. To finish the backend setup, run these from Supabase Dashboard.

### 1. Create tables and policies

Open Supabase Dashboard > SQL Editor, then run:

1. `docs/supabase_schema.sql`
2. `docs/supabase_seed_reference_data.sql`

### 2. Create storage buckets

Open Supabase Dashboard > Storage, then create:

- `public-assets`
- `organization-media`
- `user-documents`

Recommended privacy:

- `public-assets`: public
- `organization-media`: public read, restricted write by RLS/policies later
- `user-documents`: private

Run `docs/supabase_storage_policies.sql` after creating the buckets.

### 3. Deploy the admin Edge Function

The Flutter app must not store the Supabase service role key. Sensitive admin
operations such as changing an employee password or deleting the Auth user run
through this Edge Function:

`supabase/functions/admin-manage-user/index.ts`

Deploy it from a machine with the Supabase CLI:

```sh
supabase functions deploy admin-manage-user --project-ref fudofaeumfzwrndbppap
```

The function uses the built-in Supabase Edge Function secrets
`SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY`.

### 4. Auth setting for in-app registration

For the current in-app registration flow, Supabase Auth must return a session immediately after sign up. In Supabase Dashboard > Authentication > Providers > Email, turn off email confirmation while we are using direct in-app registration.

If email confirmation stays on, Supabase creates the auth user but does not give the app a session, so RLS correctly blocks writing `profiles`, `registration_requests`, and private documents. A later production alternative is to keep confirmation on and move registration creation to an Edge Function with server-side permissions.

## How to let Codex run SQL directly later

Provide one of these, only if you want Codex to run the SQL instead of pasting it in the dashboard:

- Supabase database connection string from Project Settings > Database.
- If the direct host `db.<project-ref>.supabase.co` does not resolve, use the Session pooler connection string from Project Settings > Database > Connection pooling.
- Or Supabase access token for the Supabase CLI.

Do not use the publishable key for backend setup. It is only for app/client access.
