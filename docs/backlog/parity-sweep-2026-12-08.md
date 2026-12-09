# Parity sweep against official SDKs/API, 2026-11-08 to 2026-12-08 (registered 2026-12-08)

> Status: 📝 registered, not started | Last sync of this SDK: images/search
> 2026-11-08 (`fe9e9d6`), fonts/cache/overlay 2026-11-22 (tag
> `v0.4.0-alpha.2`); last full gap-sweep 2026-08-21 (`docs/DECISIONS.md`).
> Sources: GitHub releases of `youversion/platform-sdk-{kotlin,swift,react,
> reactnative-expo}` (`gh api .../releases`, 2026-12-08) and
> `developers.youversion.com/llms.txt` + `/api/*` reference pages (public).
> Items with their own section above (Images, Notes, Caching) are not repeated.

| # | Change | Source / date | In Dart SDK? | Priority |
|---|---|---|---|---|
| P1 | Kotlin 3.0.0 BREAKING: models no longer data classes; network exception `Reason` became a class; 401/403 keep server details; 400 bodies parsed as validation issues | kotlin 3.0.0, 2026-11-12 | n/a (Kotlin API shape); server-detail + validation-issue parsing: **no** | medium |
| P2 | Swift 5.8.0: centralized HTTP status error mapping | swift 5.8.0, 2026-12-02 | partial (`reasonForStatus` per client) | low |
| P3 | Videos / Content Library API (`/v1/videos`, detail, playlists, video search, `videos` array in `search-unified`) | react core 3.1.0 2026-11-30; kotlin 3.1.0, swift 5.8.0 2026-12-02; `/api/videos` | **no** | low (app has no video use) |
| P4 | Verse markers + configurable verse actions in reader UI; note indicator in `BibleText` | kotlin 3.1.0; react 3.2.0 "Save" verse action | **no** | medium (with Notes) |
| P5 | `X-YVP-Installation-Id`: React stopped sending a placeholder, uses the persisted id | react core 3.2.0, 2026-12-04 | optional `installationId` per client; check the app passes one | low |
| P6 | Licenses API `GET /v1/licenses` (`developer_id`, `bible_id`, `all_available`; license lists its Bible ids) | `/api/licenses` (date not shown) | **no** | **high**: DECIDED 2026-12-08 (owner), adopted; own item "Licenses API client" below |
| P7 | Permissions API `GET /v1/apps/{app_id}/permissions` (what the user already granted; enum shows `highlights`) | `/api/permissions` | **no** | medium (scope upgrade for notes) |
| P8 | Apps API `GET /v1/apps/{app_id}` | `/api/apps` | **no** | low |
| P9 | Swift: VOTD refreshes expired default access tokens | swift 5.8.0 | not verified what "default access token" means for VOTD | low, NOT VERIFIED |
| P10 | Session recovery when a stale tab holds expired credentials; Notes grants bound to the verified account | react core 3.2.0 | **no** (token storage is the app's) | low |
| P11 | Language ranges guide (`/guides/language-ranges`) | llms.txt | not re-read; compare with `listBibles`/search handling | NOT VERIFIED |

No deprecation of an endpoint this SDK calls was found in these release
notes. The site changelog page (`/changelog.md`) renders client-side and
could not be read (NOT VERIFIED). Next step: one item per accepted row.

## Owner decisions 2026-12-08 (images, notes, caching, licenses)

Owner answer "sim, recomendações" (2026-12-08) to every open question of the
four sections above. Recorded in each section; the app side is in
`bible_with_me/docs/BACKLOG.md` § "Decisões do Samuel sobre imagens, notas,
cache e licenças (2026-12-08)" and `bible_with_me/docs/ADR/0002-…` Emenda 2.

**Order:** (1) Caching compliance (C1-C3, removes `defaultContentLifetime`) →
(2) Licenses API (item below) → (3) Verse images gaps → (4) Notes API. One tag
per step that the app needs, or grouped if they land together.
