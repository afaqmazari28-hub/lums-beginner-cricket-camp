# LUMS Beginner Cricket Camp — setup guide

This version uses **Supabase** for a shared database, administrator authentication and image storage. It is a static HTML/CSS/JavaScript website and can be hosted on Cloudflare Pages, Netlify or another static host.

## Before you start

You need:
- A Supabase account and a new project.
- Your existing hosting account (for example Cloudflare Pages).
- The camp badge is included at `assets/camp-badge.webp` and is loaded locally immediately, before Supabase finishes loading. You can still replace it later from the admin panel.

## Step 1 — Create the database

1. Open https://supabase.com and create a project.
2. Open **SQL Editor** in the Supabase dashboard.
3. Open `supabase-setup.sql` from this project, copy all its contents and run it.
4. The script creates the tables, access rules and two image buckets.

## Step 2 — Create the administrator account

1. In Supabase, open **Authentication → Users**.
2. Create an account using an email address controlled by the camp administrator.
3. Copy the user's UUID.
4. Return to SQL Editor and run this statement, replacing the placeholder with the UUID:

```sql
insert into public.admin_users(user_id)
values ('YOUR_AUTH_USER_UUID');
```

Do not share the admin password or give admin access to ordinary members. You can add another authorised admin by creating another Auth user and inserting that user's UUID into `admin_users`.

## Step 3 — Connect the website to Supabase

1. In Supabase, open **Project Settings → API** (or **Data API** depending on dashboard version).
2. Copy the Project URL.
3. Copy the public **anon/publishable** key. Never use the `service_role` or secret key in browser code.
4. Open `app.js`.
5. Replace:

```js
const SUPABASE_URL = "https://qglxkwbcvpgshwdfnjxa.supabase.co";
const SUPABASE_ANON_KEY = "sb_publishable_U1wd_QPG0kR4C6TJPupk2g_uYsqSe9L";
```

with your own Project URL and anon/publishable key.

## Step 4 — Configure secure server-side registration

The registration form sends its Turnstile token and form details to the Supabase Edge Function `register-camp-member`. That function verifies the token with Cloudflare and then saves the registration. The database RPC is restricted to the Supabase `service_role`, so visitors cannot bypass CAPTCHA by calling the RPC directly from the browser.

1. Install the Supabase CLI and sign in: `supabase login`.
2. Link this folder to your Supabase project: `supabase link --project-ref YOUR_PROJECT_REF`.
3. In Cloudflare Turnstile, copy the **Secret key** (not the Site key).
4. In Supabase Project Settings → API, copy the `service_role` secret key. This key is highly privileged: never put it in `app.js`, HTML, GitHub, or any browser-visible file.
5. Set both secrets in Supabase Edge Functions:

```bash
supabase secrets set TURNSTILE_SECRET_KEY=YOUR_TURNSTILE_SECRET_KEY SUPABASE_SERVICE_ROLE_KEY=YOUR_SERVICE_ROLE_KEY
```

6. Deploy the registration function:

```bash
supabase functions deploy register-camp-member
```

7. In the Cloudflare Turnstile dashboard, make sure the widget allows the exact hostname used by your live Cloudflare Pages website.
8. If you already ran an older version of `supabase-setup.sql`, open `registration-security-patch.sql` in Supabase SQL Editor and run it. This is important: the registration RPC must be executable by `service_role`, not `anon`.

The function source is in `supabase/functions/register-camp-member/index.ts`. Its public gateway setting is in `supabase/config.toml`; the function itself performs server-side CAPTCHA verification before saving anything.

## Step 5 — Run it locally

Keep all files in the same folder:
- `index.html`
- `styles.css`
- `app.js`
- `supabase-setup.sql`
- `registration-security-patch.sql`
- `SETUP.md`
- `assets/camp-badge.webp` (included)

In VS Code, open Terminal in this folder and run:

```bash
python -m http.server 8000
```

Then visit `http://localhost:8000`.

You can also use the VS Code Live Server extension. Do not test by double-clicking the HTML file; use a local web server.

## Step 6 — Deploy

Upload the project folder to your existing Git repository / hosting provider and redeploy. Your host should serve `index.html` from the project root.

## What the admin can change

After signing in through the **Admin** button:
- Website heading, subtitle, homepage description and About text.
- Hero background image, logo and overlay colour.
- Practice days, time, venue, equipment, what to bring and weekly frequency.
- Add, edit and delete fixtures, dates, venues, results and statuses.
- Edit or delete squad members and their profile pictures.
- Export private squad details as a CSV file.

Changes are stored in Supabase and appear to other visitors after refresh.

## Important security and privacy notes

- The browser only contains the public anon/publishable key. Row Level Security (RLS) policies protect the private registration table and admin functions.
- Never put a Supabase service-role/secret key in `app.js`, HTML, GitHub or a public hosting dashboard.
- Turnstile helps reduce automated spam, but it does not prove that a submitted LUMS ID or email belongs to a current LUMS student. For a campus-only registration process, add student email verification and/or have an administrator verify each registration before publishing it.
- Public profile names, roles and profile photos are visible on the website. Do not upload anyone's picture without permission.
- The current form adds a public squad card immediately after successful registration. If you prefer approval before publication, I can change it to a pending-approval workflow.
- Registration now requires server-side Cloudflare Turnstile verification through the included Supabase Edge Function. The database registration RPC is restricted to the service role. For a high-traffic launch, consider adding rate limiting and an administrator approval step as additional safeguards.
- This is a flexible admin panel for the content and features included here, not literally unrestricted editing of the underlying source code or database schema. Structural changes still require a developer.

## Troubleshooting

- **"Connect Supabase first"**: check that both project values in `app.js` are correct and that the page is reloaded.
- **Admin says unauthorised**: make sure you inserted the exact Auth user's UUID into `public.admin_users`.
- **No fixtures or members appear**: confirm that the SQL script ran successfully and check the browser console for Supabase errors.
- **Images fail**: confirm that both storage buckets exist and that the storage policies from the SQL script were created.
- **Registration says security verification failed or is unavailable**: confirm the `register-camp-member` Edge Function is deployed, both `TURNSTILE_SECRET_KEY` and `SUPABASE_SERVICE_ROLE_KEY` are set in Supabase, and the live hostname is allowed in Cloudflare Turnstile.
- **Registration says LUMS ID already registered**: each LUMS ID can be registered only once; contact the camp administrator if the earlier registration needs correction.
- **Changes do not appear on another device**: make sure both devices are using the same deployed website and the same Supabase project.
