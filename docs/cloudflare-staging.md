# Cloudflare static staging

This is preparation only. Fly remains the production host and the main-branch
workflow continues to deploy it. `wrangler.jsonc` defines one asset-only Worker:
it has no application script, adapter, custom domain, or automatic deployment.
`workers_dev` and version preview URLs are disabled to avoid publishing a preview
without a separate decision. Do not merge a provider-specific privacy notice into
Fly's release path before the approved cutover.

## Build and local check

Use Node 22.19 or later within Node 22, pnpm 10.34.5 and Typst 0.15.1. Install
from the lockfile with `pnpm install --frozen-lockfile`, then run `pnpm build`.
The ordinary `dist/` output is portable. `pnpm exec wrangler dev --local` serves
it locally with Cloudflare's static asset routing. Check `/`, `/blog`, a blog
article, `/cv`, the legal pages, stylesheets and `/CV_EN.pdf`. Wrangler is pinned
in the lockfile; `pnpm exec wrangler deploy --dry-run` checks deployment
configuration without uploading.

`cloudflare-hosting-draft.de.txt` records the wording accepted for staging, not
the live privacy notice. Review the open legal questions before publication.
The staging branch and its artifact contain this candidate. Do not merge this
branch into the Fly release path: switch the production workflow and notice
together only during the approved cutover after staging passes.
The direct upload path deploys the built `dist/` with `pnpm exec wrangler deploy`
only after separate authorization. A public workers.dev preview requires its own
authorization and configuration; this repository does not enable it. Connecting
Workers Builds to the repository also requires separate authorization. Do not
upgrade to a paid plan if a build cannot run.

## Authorized cutover and rollback

The existing zone is active on Free with full DNS. Cloudflare documents an
active zone and a Worker as prerequisites for a Custom Domain. This does not
prove a specific attachment will succeed, and an existing CNAME conflicts with
it. Before any authorized change, save the actual apex and exact www origin
records, TTLs and proxy settings, plus the Fly workflow and Fly privacy wording.
Preserve MX, wildcard, analytics, worktime and Pangolin routes.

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
separate operation requiring authorization. A locally successful preview does
not prove public TLS, DNS propagation, Cloudflare account limits or PDF range
behavior. Keep the ordinary Astro artifact for a future move.

References: [Static assets](https://developers.cloudflare.com/workers/static-assets/),
[Custom Domains](https://developers.cloudflare.com/workers/configuration/routing/custom-domains/),
[Redirect Rules](https://developers.cloudflare.com/rules/url-forwarding/).
