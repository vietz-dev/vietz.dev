# Cloudflare static hosting

The site uses an asset-only Cloudflare Worker: there is no application script,
server adapter or automatic deployment. The GitHub workflow builds the static
site and checks the deployment configuration, but does not publish it. After
cutover, updates require a direct upload; connecting Workers Builds to this
repository requires a separate decision.

## Build and direct upload

Use Node 22.19 or later within Node 22, pnpm 10.34.5 and Typst 0.15.1. Install
from the lockfile with `pnpm install --frozen-lockfile`, then run `pnpm build`.
The ordinary `dist/` output is portable. `pnpm exec wrangler dev --local` serves
it locally with Cloudflare's static asset routing. Check `/`, `/blog`, a blog
article, `/cv`, the legal pages, stylesheets and `/CV_EN.pdf`. Wrangler is pinned
in the lockfile; `pnpm exec wrangler deploy --dry-run` checks deployment
configuration without uploading.

After authorization, `pnpm exec wrangler deploy` uploads `dist/` to the Worker
named in `wrangler.jsonc`. The checked-in configuration disables workers.dev and
version preview URLs. The staging preview was enabled using a separate temporary
configuration; a later upload with this configuration disables workers.dev.
Do not upgrade to a paid plan if a build cannot run.

The approved Cloudflare hosting wording and the build-only workflow must be
released together during the authorized cutover. `cloudflare-hosting-draft.de.txt`
records the wording and remaining verification limits. Until then, the current
Fly release, its privacy notice and its automatic main-branch deployment remain
in place.

## Authorized cutover and rollback

The existing zone is active on Free with full DNS. Cloudflare documents an
active zone and a Worker as prerequisites for a Custom Domain. This does not
prove a specific attachment will succeed, and existing web records can conflict.
Before changing them, save the actual apex and exact www origin records, TTLs and
proxy settings, plus the Fly workflow and Fly privacy wording. Preserve MX,
wildcard, analytics, worktime and Pangolin routes.

After staging and legal approval, and only in an authorized window:

1. Switch the production workflow and hosting notice together; keep the Fly app,
   certificate and previous release available for rollback.
2. Attach the apex as the Worker's Custom Domain, resolving conflicting web DNS
   records only within the window. Cloudflare creates the record and certificate.
3. Create a proxied exact www DNS record and an exact-host HTTPS Redirect Rule
   to the apex. Preserve the request path and query string; do not use Worker code.
4. From outside the home network, verify both certificates, apex and www, the
   path-and-query redirect, homepage, blog, assets, legal pages, PDF and analytics.
5. If checks fail in the approved window, detach the Custom Domain, remove the
   redirect and restore the saved Fly DNS records, TTLs and proxy settings. Restore
   the Fly workflow and Fly-specific notice together and verify Fly can release.

Leave Fly running through DNS propagation and stability checks. Retiring it is a
separate operation requiring authorization. A successful preview does not prove
public TLS on the custom domains, DNS propagation or Cloudflare account limits.
Cloudflare Static Assets returns the whole PDF for range requests. Keep the
ordinary Astro artifact for a future move.

References: [Static assets](https://developers.cloudflare.com/workers/static-assets/),
[Custom Domains](https://developers.cloudflare.com/workers/configuration/routing/custom-domains/),
[Redirect Rules](https://developers.cloudflare.com/rules/url-forwarding/).
