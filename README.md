# DesignVault

A project workspace for website designs, private original ZIP storage, and shareable client preview links.

## Current source features
- Supabase email/password sign-in and admin allowlist check.
- Create and list projects with a published website preview URL.
- Upload original ZIP files to a private Supabase Storage bucket.
- Create shareable, revocable client preview tokens.
- Client preview page embeds the already-published website; the client page has no source ZIP download control.
- Admin can create new share links, download source via a short-lived signed URL, and delete project records/source.
- Supabase schema with RLS and private bucket policies.
- Netlify routes for `/admin` and `/p/:token`.

## Honest limitations
This code previews websites that are already deployed to a hosting URL (e.g. Netlify). It does not yet automatically publish uploaded ZIPs. The share token gates the DesignVault preview page, but it cannot make the underlying deployed website URL private: if someone obtains that URL, they can visit it directly. The source ZIP remains in private storage and admin-only controls generate a temporary download link. This source has been pushed to GitHub but has not been deployed or integration-tested against your Netlify/Supabase accounts from this chat.

## Setup steps
1. Create a Supabase project and enable Email/Password authentication.
2. In Supabase SQL Editor, run `supabase/schema.sql`.
3. Create your own Auth user from Supabase Auth (or the admin page after configuration).
4. In Supabase Auth > Users, copy your user UUID. In SQL Editor run `insert into public.admin_users(user_id,email) values('YOUR_AUTH_USER_UUID','your-admin-email');` replacing both values.
5. Copy the Supabase Project URL and anon/public key into `js/config.js`. Only the anon key belongs in frontend code; never expose the service-role key.
6. Connect this GitHub repository to Netlify and deploy the `main` branch.
7. In Netlify Site configuration > Environment variables, set `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` for the preview function. Keep the service-role key secret.
8. Open `/admin`, sign in with the allowlisted account, add a project, enter its published HTTPS URL, and upload the original ZIP.
9. Copy the share link and test in an incognito browser on phone and desktop.

## Client sharing checklist
- Preview website should be responsive and deployed before creating a DesignVault link.
- Do not include customer data, private credentials, `.env` files, or API keys in ZIP uploads.
- Test the client preview URL and the deployed website URL separately.
- To revoke a link, deactivate or delete its row in `share_links` using Supabase Table Editor. A dashboard revoke action will be added next.
- The current delete flow removes project database data, links, and ZIP object; it does not delete the separate Netlify deployment.

## Project structure
- `index.html` — DesignVault intro page
- `admin.html` — sign-in and project management UI
- `client.html` — token-based client preview page
- `js/config.js` — public Supabase URL/anon key config
- `supabase/schema.sql` — tables, RLS, private source bucket policies
- `netlify/functions/preview.mjs` — server-side share token validation
- `netlify.toml` — hosting and clean URL routes

For a real launch, add automated tests, link revoke UI, deployment integration, stricter CSP/frame controls, and custom domain/HTTPS checks.