# School Certificate Manager

Bangla-first online result certificate app with:
- Supabase email/password authentication
- Admin and teacher roles
- Shared certificate template settings (admin-editable)
- Single certificate entry with live preview
- CSV bulk import with preview/validation and batch insert
- Cloud-backed certificate list and browser print-to-PDF
- RLS policies for authenticated school users

## Setup
1. Create a Supabase project (or use a dedicated school project).
2. Run `supabase/migrations/202612200001_certificate_system.sql` in the SQL editor.
3. Create the first user in Supabase Auth, then promote them to admin:
   `update public.profiles set role='admin' where id=(select id from auth.users where email='ADMIN_EMAIL');`
4. Copy `config.example.js` to `config.js`; set the project URL and publishable/anon key. Do not expose service-role keys.
5. Deploy the Edge Function in `supabase/functions/create-teacher/index.ts` as `create-teacher`, with JWT verification enabled.
6. Deploy this folder as a static site (GitHub Pages, Netlify, or Vercel). Add `config.js` at deploy time; keep it out of public source if desired.
7. In Supabase Auth, set the allowed site URL and redirect URLs to your deployed domain.

## Notes
- The app code is in a separate subdirectory/branch; it does not replace the repository's existing default branch.
- The certificate background is currently a clean HTML recreation of the form layout. Upload the supplied original scan as a background asset and map the overlay positions if pixel-perfect reproduction is required.
- CSV headers: `name,father,mother,dob,roll,className,year,upazila,district,established,grade,achievement,serial`.
- Teacher accounts should be created by an Admin using the Edge Function; public self-signup should remain disabled.
