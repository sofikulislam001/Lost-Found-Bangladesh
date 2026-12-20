# School Certificate Manager

Bangla-first online school certificate manager.

## Features
- Supabase email/password login for Admin and teachers
- Admin-managed shared certificate template
- Single certificate entry with live preview and print-to-PDF
- CSV bulk upload with preview and validation
- Cloud-backed certificate records
- Row Level Security on all school module tables

## Current backend
This app is connected to the existing Supabase project `bct-viral-studio`:
- URL: `https://miqwbkryyfupetvzaikw.supabase.co`
- Tables: `school_staff_profiles`, `school_certificate_templates`, `school_certificate_records`
- Teacher Edge Function: `school-create-teacher`

The module uses isolated `school_*` tables and does not modify the project's existing business data. The browser config uses only the Supabase publishable key; never put a service-role key in the frontend.

## Deploy on Vercel
1. Import this GitHub repository into Vercel.
2. Select branch `school-certificate-system`.
3. Set **Root Directory** to `school-certificate-system`.
4. Framework preset: **Other**; Build Command: leave empty; Output Directory: `.`.
5. Deploy. The app already includes `config.js` with the public Supabase URL and publishable key.
6. In Supabase Dashboard → Authentication → URL Configuration, set the deployed domain as the Site URL. Add the deployed domain to Redirect URLs if required.

## First admin
The first admin account has already been promoted in `school_staff_profiles`. Do not run a separate legacy `profiles` migration.

## CSV format
Headers:
`name,father,mother,dob,roll,className,year,upazila,district,established,grade,achievement,serial`

Save CSV as UTF-8.
