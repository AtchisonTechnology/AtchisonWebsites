# CLAUDE.md

Guidance for Claude Code when working in the **gosai** site.

# gosai.link

Short links for social posts (WEB-59): a redirect-only Netlify site. No pages,
no Bridgetown. Every path 302s to a real page with the same four UTM tags the
long link carries. saipodcast.com stays for podcasts and anything typed or
heard; do not touch it.

**Netlify site:** `gosai-link`, base directory `gosai`, build command
`ruby bin/generate`, publish directory `public` (both from `netlify.toml`).

## Nothing here is hand-edited

Links are made with each article, with no step for Lee or Sam. `bin/generate`
reads `SoftwareArchitectureInsights/src/_articles/*.md` (front matter `slug`,
`title`, `date`) and `links/campaigns.yml`, and writes:

- `links/codes.csv` — append-only: slug, code, date. A code never changes and is
  never reused. Code = 4 characters from `23456789abcdefghjkmnpqrstuvwxyz`, from
  a hash of the slug; a collision takes the next free code.
- `links/retired.csv` — append-only: an article that left `src/_articles/`,
  with the date. Its links keep redirecting and are marked retired.
- `public/_redirects` — every redirect, 302, catch-all `/*` last.
- `LINKS.md` — the registry, one row per link. C.J. points people at it.

Each article gets 24 links: `<code><p|x|t><n>`, `p` = LinkedIn 1-6, `x` = X
1-9, `t` = Threads 1-9. Tags in the order source, medium, campaign (the slug),
content (`post-<n>`). Uppercase paths are listed too; Netlify ignores a
trailing slash.

How they stay in step: `.github/workflows/gosai-links.yml` runs the generator
on a pull request that touches `src/_articles/` or `gosai/links/campaigns.yml`
and commits the results to the same branch; Netlify's build here runs it again.
To run it yourself: `ruby gosai/bin/generate` from the repo root.

Non-article campaigns (webinar, Academy, courses, books) go in
`links/campaigns.yml`, added in the pull request of the page they promote.

## Rules

- 302 only, no `force = true`, no pages (a real file in `public/` would win).
- The incoming query string is dropped; only the rule's tags are carried.
- Nothing here changes redirects on any other site.
