# CLAUDE.md

Guidance for Claude Code when working in the **saipodcast** site.

# saipodcast.com

The short-link domain (WEB-49): a redirect-only Netlify site. No pages, no
Bridgetown, no build. Every path 302s to a real page on
softwarearchitectureinsights.com or atchisonacademy.com with UTM tags.

**Live URL:** https://saipodcast.com
**Netlify site:** `saipodcast`, base directory `saipodcast`, no build command,
publish directory `public` (from `netlify.toml`).

## Files

- `netlify.toml` — every redirect, in order. The catch-all `/*` stays last.
- `LINKS.md` — the link registry. **Any pull request that adds, changes or
  removes a redirect updates it in the same pull request.** One row per path;
  paths are never reused; retired paths stay, marked retired with the date.
- `public/robots.txt` — the only file published.

## Rules

- 302 only, no `force = true`, tags in the order source, medium, campaign,
  content.
- Nothing here changes redirects on any other site. Old short links
  (leeatchison.com/adventures, softwarearchitectureinsights.com /cost,
  /worksheet, /academy) stay live forever.
