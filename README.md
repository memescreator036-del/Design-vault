# DesignVault

DesignVault is a private project workspace for website work: it stores original ZIP archives privately, records an already-published website URL, and creates shareable client-preview links that can be revoked.

## What the repository now contains

- Customer-facing DesignVault showroom homepage with responsive product/service categories, category filters, solution inquiry CTAs, custom project brief form, and moderated public comment area.
- Supabase tables and RLS additions for customer project requests and pending/approved showroom comments (see the additional SQL at the end of `supabase/schema.sql`).

- Supabase email/password sign-in and admin allowlist check.
- Admin project creation and listing.
- Original ZIP upload to a private Supabase Storage bucket (50 MB limit).
- Random 192-bit share tokens, validated server-side by a Netlify Function.
- Client preview pages with an embedded website and an open-in-new-tab fallback for sites that block iframe embedding.
- Admin controls to create additional client links, revoke active links, archive/reactivate projects, download source ZIPs through 60-second signed URLs, and delete project records/source files.
- Supabase tables, RLS policies, and private bucket policies in `supabase/schema.sql`.
- Netlify routes for `/admin` and `/p/:token`.

## Important: what is and is not automatic

This is a real project workspace, not a website builder or automatic ZIP publisher. The website must already be hosted at a public HTTPS URL before you add it. DesignVault stores the source ZIP privately and shares a preview wrapper pointing to that hosted site.

The preview token protects the DesignVault preview route. It does **not** make the destination website private: anyone who obtains the original hosted URL can open it directly. Also, some external sites block iframe embedding; the client page provides an open-in-new-tab fallback. Do not upload confidential client information or production secrets into a public preview site.

The connected Supabase project (`msgvsmkggydxyjmaqjzv`) now has the DesignVault `admin_users`, `projects`, and `share_links` tables, RLS policies, and private `project-source` bucket applied from this repository's schema. The frontend config now uses that project's URL and public publishable key. The project also contained existing `profiles` and `vault_sites` tables; those were left untouched. **The admin account allowlist, Netlify secret variables, deployment, and live end-to-end testing are still outstanding.** Do not tell a client the platform is live until those steps and smoke tests are complete.

## Setup and launch

1. In Supabase, enable Email/Password authentication.
2. Run `supabase/schema.sql` in the project's SQL Editor. If policies or tables already exist, inspect them first; do not blindly rerun a migration that may conflict.
3. Create your admin account in Supabase Auth and copy its user UUID.
4. In SQL Editor, allowlist that account: `insert into public.admin_users(user_id,email) values('YOUR_AUTH_USER_UUID','your-admin-email');` Replace both values. Use the same email as the Auth account.
5. In `js/config.js`, set the correct Supabase project URL and anon/public key. Only the anon key belongs in frontend code; never add a service-role key here or commit it to GitHub.
6. Connect this repository to Netlify and deploy the `main` branch with the repository root as the publish directory and `netlify/functions` as the functions directory (as specified in `netlify.toml`).
7. In Netlify environment variables, set `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` for the preview function. Keep the service-role key secret. Redeploy after setting them.
8. Open the deployed `/admin` route, sign in with the allowlisted account, and add a project. Enter its public HTTPS site URL and upload its original ZIP.
9. Open the generated `/p/<token>` link in a signed-out/incognito browser and on a phone. Confirm it displays or offers the new-tab fallback.
10. Confirm the admin can revoke a link and that the revoked link returns “Preview link unavailable.” Test ZIP download, archive/reactivate, and delete on a disposable test project before storing important client work.

## Security notes

- Never commit Supabase service-role keys, passwords, client private data, or `.env` files.
- The private source bucket is restricted by RLS to allowlisted admins.
- Share tokens are random and checked by the server-side function; revoked links are not returned.
- Client/admin pages set noindex/nofollow, but this is not access control.
- Use only public-ready content on the separately hosted client website. A DesignVault share link does not hide the destination URL.
- Keep a backup of source ZIPs and project data before deletion or major schema changes.

## Project structure

- `index.html` — DesignVault intro page
- `admin.html` — sign-in and private project management workspace
- `client.html` — token-based client preview page
- `styles.css` — responsive visual styles
- `js/config.js` — public Supabase URL/anon-key configuration (owner must fill this in)
- `supabase/schema.sql` — tables, RLS, and private source bucket policies
- `netlify/functions/preview.mjs` — server-side share-token validation and project lookup
- `netlify.toml` — hosting and clean URL routes

## Showroom launch checklist

- Run the new customer-request and showroom-comment SQL at the end of `supabase/schema.sql` in the connected Supabase SQL Editor; inspect the current schema first and confirm the policies apply cleanly.
- Sign in to `/admin` with an allowlisted admin account and confirm it can read `customer_requests` and moderate `showroom_comments` (the current admin screen still needs a requests/comments moderation panel to make this convenient).
- Add server-side anti-spam/rate limiting and a privacy notice before promoting public intake broadly. The current public form writes through Supabase anon key and RLS; do not treat that as a complete abuse-prevention layer.
- Verify order-request insertion and pending comment submission with a test entry, then remove the test data and approve a sample comment.

## Remaining launch work

- Fill in the owner's real Supabase public configuration.
- Apply/verify the SQL schema and allowlist the actual admin account.
- Add the secret Netlify environment variables and deploy.
- Run the end-to-end checks above against the live deployment.
- For a future automatic publish feature, build a controlled ZIP extraction/deployment pipeline; do not claim uploaded ZIPs are published today.
