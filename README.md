# DesignVault

DesignVault is a private website-project workspace and client preview showroom.

## Features
- Customer showroom with searchable solution categories and custom-project inquiry form.
- Moderated public comment section.
- Supabase email/password admin sign-in with an admin UID allowlist.
- Project records for an already-published HTTPS website.
- Private source ZIP storage (50 MB maximum).
- Revocable, random 192-bit client preview links.
- Admin tools to add projects, create/revoke links, archive/reactivate projects, download source ZIPs, and delete a project.
- Server-side Netlify Function validates preview tokens before returning the project preview URL.

## Important limitations
This is a project/preview manager, not an automatic website builder or ZIP publisher. A project must already be hosted at a public HTTPS URL before it can be added. The original ZIP is stored privately; the preview link displays the existing hosted website. The hosted URL itself remains public, and some sites block iframe embedding (the preview page provides an open-in-new-tab fallback). Do not store client secrets or confidential material in a public preview site.

## Current connected Supabase project
- Project ref: `ykvbuudlrwdnhgwraqmv`
- URL: `https://ykvbuudlrwdnhgwraqmv.supabase.co`
- Frontend configuration: `js/config.js` contains only the public publishable key.
- Core tables, RLS policies, showroom tables, and private `project-source` bucket are applied.
- Admin allowlist contains the account UUID supplied by the owner.

## Deploy
1. Connect this repository to Netlify (repository root as publish directory; `netlify/functions` as functions directory, per `netlify.toml`).
2. In Netlify site settings → Environment variables, add:
   - `SUPABASE_URL` = `https://ykvbuudlrwdnhgwraqmv.supabase.co`
   - `SUPABASE_SERVICE_ROLE_KEY` = Supabase secret/service-role key (server-side only; never commit it to GitHub or put it in `js/config.js`).
3. Trigger a fresh deploy after setting the variables.
4. Open `/admin` and sign in using the allowlisted Supabase Auth account.
5. Add a disposable test project using a public HTTPS preview site and a small ZIP. Verify project listing, generated client link, ZIP download, link revocation, archive/reactivate, and deletion.
6. Test the generated `/p/<token>` link in a signed-out browser and on a phone. Some destination websites block iframe display, so check the open-in-new-tab fallback too.
7. Test the showroom inquiry and comment forms, then remove test submissions.

## Security
- Never commit passwords, `.env` files, or Supabase service-role/secret keys.
- Public frontend code must use only the publishable/anon key.
- Admin-only tables and private storage use RLS allowlist policies.
- The preview function uses the server-side service key to validate active share links; keep it in Netlify environment variables.
- Public forms use RLS for submission but still need rate limiting/anti-spam before being promoted widely.

## Files
- `index.html` — customer showroom and inquiry forms
- `admin.html` — admin login and workspace
- `client.html` — share-token client preview
- `styles.css` — responsive design
- `js/config.js` — public Supabase project configuration
- `supabase/schema.sql` — full database schema, RLS, and storage policies
- `netlify/functions/preview.mjs` — server-side preview-token validation
- `netlify.toml` — Netlify routes and function configuration

## Launch status
Supabase schema and admin allowlist are set up and verified. GitHub frontend config and schema documentation are updated. Netlify secret environment variables, fresh deployment, and live end-to-end admin/client testing still need to be completed.