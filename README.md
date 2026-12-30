# Arunachalaa Enterprises — Daily Load Management

Mobile-friendly PWA starter for a shared transport load register.

## Included
- Android/iPhone-friendly responsive interface
- Username/password login screen
- One admin role (add, edit, delete) and viewer role (read-only)
- Daily load register: date, vehicle, company, tonnes, material, delivery and remarks
- Daily, monthly, company-wise and vehicle-wise summaries
- CSV export and historical records
- Supabase database with row-level security

## Current status
This is a testable source package, not yet a hosted live app. Shared login and cloud data become active after Supabase setup and deployment.

## Cloud setup (when you are ready)
1. Create a Supabase project.
2. Run `supabase/schema.sql` in the Supabase SQL Editor.
3. Create four Supabase Auth users with private internal email addresses and passwords. These emails are for backend account provisioning only; app users sign in with usernames.
4. Insert each Auth user's UUID into `public.profiles` with a unique username. Assign one `admin` and three `viewer` roles.
5. Deploy `supabase/functions/login-by-username/index.ts` as the `login-by-username` Edge Function. Set the function secrets `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY`. The service-role key must remain server-side and must never be placed in the browser.
6. Copy `.env.example` to `.env` and set the project URL and anon key.
7. Run `npm install` and `npm run dev` to test locally. For production run `npm run build` and deploy `dist` to a static host such as Vercel or Netlify, adding the same two Vite environment variables.

## Security notes
- Do not expose the Supabase service-role key in the app or client environment.
- Edge Function uses service-role credentials only on the server to map username to the private Auth account, then signs in with the user's password.
- Keep the four usernames and passwords private.
- Row-level security is what enforces read-only viewer access.

## Reports
CSV exports open in Excel. PDF export and saved vehicle/company dropdown masters can be added in a later iteration.
