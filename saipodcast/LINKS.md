# saipodcast.com link registry

Every link on saipodcast.com, one row per path. Lee asks what a link is for; Leo answers from this file.

## How to add a link

1. Add the redirect to `netlify.toml` (302, tags in the order source, medium, campaign, content).
2. Add its row here.
3. Same pull request. A link never exists without its entry.

Rules: paths are never reused. A retired path stays in this file, marked retired with the date. Tags for talks, books, courses and QR codes are agreed with Lee first. Blast Radius paths use `utm_source=blast-radius`.

Tags are written `source / medium / campaign / content`.

| Path | Destination | Tags | Date created | Created for | Where used |
| -- | -- | -- | -- | -- | -- |
| `/subscribe` | `https://softwarearchitectureinsights.com/subscribe/` | `sai-podcast` / `podcast` / `evergreen` / `subscribe` | 2026-12-13 | Subscribe link for the SAI podcast | SAI podcast house ads (see `Software Architecture Insights/Podcast/Ads/Campaigns.md`) and anywhere Lee says a link aloud |
| `/academy` | `https://atchisonacademy.com/` | `sai-podcast` / `podcast` / `evergreen` / `academy` | 2026-12-13 | Atchison Academy home | SAI podcast house ads (see `Software Architecture Insights/Podcast/Ads/Campaigns.md`) and anywhere Lee says a link aloud |
| `/cost` | `https://atchisonacademy.com/courses/architecting-for-cost/` | `sai-podcast` / `podcast` / `evergreen` / `cost` | 2026-12-13 | Architecting for Cost course | SAI podcast house ads (see `Software Architecture Insights/Podcast/Ads/Campaigns.md`) and anywhere Lee says a link aloud |
| `/worksheet` | `https://atchisonacademy.com/free/cost-attribution-worksheet/` | `sai-podcast` / `podcast` / `evergreen` / `worksheet` | 2026-12-13 | Cost Attribution Worksheet | SAI podcast house ads (see `Software Architecture Insights/Podcast/Ads/Campaigns.md`) and anywhere Lee says a link aloud |
| `/assessment` | `https://leeatchison.com/ai-cost-assessment/` | `sai-podcast` / `podcast` / `evergreen` / `assessment` | 2026-12-13 | AI cost assessment; same as softwarearchitectureinsights.com/assessment | SAI podcast house ad promo-assessment-mid-1 |
| `/Assessment` (case variant of `/assessment`) | `https://leeatchison.com/ai-cost-assessment/` | `sai-podcast` / `podcast` / `evergreen` / `assessment` | 2026-12-13 | Capital-A variant; paths are case-sensitive | Not a link to say; safety net for `/assessment` |
| `/nine` | `https://atchisonacademy.com/courses/architecting-for-cost/` | `sai-podcast` / `podcast` / `evergreen` / `nine` | 2026-12-13 | Now the Cost sales page (Every Nine page retired, WEB-55); same as softwarearchitectureinsights.com/nine | SAI podcast house ad promo-everynine-mid-1 |
| `/Nine` (case variant of `/nine`) | `https://atchisonacademy.com/courses/architecting-for-cost/` | `sai-podcast` / `podcast` / `evergreen` / `nine` | 2026-12-13 | Capital-N variant; paths are case-sensitive | Not a link to say; safety net for `/nine` |
| `/9` (digit variant of `/nine`; `/9/` works too) | `https://atchisonacademy.com/courses/architecting-for-cost/` | `sai-podcast` / `podcast` / `evergreen` / `nine` | 2026-12-16 | Same destination and tags as `/nine`, in case listeners type the number | Not a link to say; safety net for `/nine` |
| `/adventures` | `https://softwarearchitectureinsights.com/subscribe/` | `adventures` / `podcast-guest` / `visibility` / `subscribe` | 2026-12-13 | Lee's guest spot on Adventures in DevOps; same as leeatchison.com/adventures | Adventures in DevOps, recorded Tue Dec 15, 2026, air date not yet known |
| `/Adventures` (case variant of `/adventures`) | `https://softwarearchitectureinsights.com/subscribe/` | `adventures` / `podcast-guest` / `visibility` / `subscribe` | 2026-12-13 | Capital-A variant; paths are case-sensitive, so without this rule it hit the catch-all | Not a link to say; safety net for `/adventures` |
| `/blastradius` | `https://softwarearchitectureinsights.com/blastradius/` | `blast-radius` / `podcast` / `promo-br-newsletter-post-1` / `subscribe` | 2026-12-13 | Blast Radius digest sign-up page | Blast Radius digest post-roll ad and show notes, used in Blast Radius episodes from Jan 1 |
| `/read` | `https://softwarearchitectureinsights.com/` | `blast-radius` / `podcast` / `evergreen` / `read` | 2026-12-30 | SAI home page, a link Lee can say aloud in Blast Radius episodes | Blast Radius episodes, Lee records by Jan 6, 2027, live by Jan 14, 2027 |
| `/br` | `https://softwarearchitectureinsights.com/blastradius/` | `sai-podcast` / `podcast` / `blast-radius-jan-push` / `listen` | 2026-12-30 | Blast Radius listen page (player, Apple Podcasts, Spotify, RSS, then the sign-up); tags approved in the UTM Standard Dec 30 | Blast Radius launch push, live by Mon Jan 11, 2027 |
| `/` and `/*` (catch-all) | `https://softwarearchitectureinsights.com/podcast/` | `sai-podcast` / `podcast` / `evergreen` / `catchall` | 2026-12-13 | The bare domain and any unknown or mistyped path land on the SAI podcast page (anyone typing saipodcast.com just heard a podcast) | Not a link to say; safety net |

Note: Blast Radius links use this domain too, so a mistyped Blast Radius link lands on the SAI podcast page. Fine for now.
