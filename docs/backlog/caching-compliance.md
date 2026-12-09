# Caching compliance with the official "Caching responses" guide (registered 2026-12-08)

> Status: 📐 designed 2026-12-09, not started (step 1, first of the order
> decided 2026-12-08; design and handoff:
> [`implementation-handoff-cache-licenses-images.md`](implementation-handoff-cache-licenses-images.md))
> | Severity: CORRECT (compliance) |
> Source: [`docs/platform-api/caching.md`](docs/platform-api/caching.md) (summary
> of https://developers.youversion.com/guides/caching, also read directly
> 2026-12-08). Rule: follow each response's `Cache-Control`; no
> `Cache-Control` or no `max-age` -> do not reuse; never hard-code a lifetime;
> key by full URL + `Vary`; never store a 5xx; `private` never in a shared
> cache; caching is not a licence to keep a copy.

**Findings (code at tag `v0.4.0-alpha.2`, read 2026-12-08):**

| # | Where | Observed | Expected | Sev. |
|---|---|---|---|---|
| C1 | `core/lib/src/content/content_lifetime.dart` (`defaultContentLifetime`, `contentLifetime`) | no usable `max-age` -> **7 days** (doc cites "same as RN/Swift/Kotlin, ADR 0020") | no `max-age` -> `null` (do not reuse) | CORRECT |
| C2 | `core/lib/src/content/api/youversion_content_client.dart` `_dedupedCached` (lines 47-60 at HEAD) and `languages` client | completed results kept for the whole client life, headers never read | in-flight dedup stays; completed results only while `max-age` - `Age` allows | CORRECT |
| C3 | `YouVersionHttpClient.getJson` | returns the body only; callers cannot read `Cache-Control`/`Age`/`Vary` | a variant that returns body + headers (or a cache policy object) | CORRECT (blocks C1/C2 and the app's passage cache) |
| C4 | all clients | 5xx never cached today (errors are not stored) | keep; add a test | ok |

Not verified: whether the official SDKs still default to 7 days (ADR 0020
claim); the guide wins either way.

### Spec

- R1 `contentLifetime` SHALL return `null` when there is no `Cache-Control`
  or no `max-age`, and for `no-store`/`no-cache`; `max-age` - `Age` clamped
  at 0 otherwise. `defaultContentLifetime` SHALL be **removed** in the next
  `0.x` (owner decision 2026-12-08: breaking change, `CHANGELOG.md` entry under
  a "Breaking" heading, minor bump).
  - R1.1 WHEN `Cache-Control: public` (no max-age) THEN `null`.
  - R1.3 WHEN no `Cache-Control` header at all THEN `null`.
  - R1.4 The symbol `defaultContentLifetime` no longer exists (compile-level
    check in the CHANGELOG migration note: "treat `null` as do-not-reuse").
  - R1.2 WHEN `max-age=100`, `Age: 40` THEN 60 s (existing test kept).
- R2 Content/languages/images clients SHALL reuse a completed response only
  while its lifetime from R1 lasts, with a cache key of the full request URL
  plus the values of the headers named in `Vary`.
  - R2.1 WHEN `max-age=60` and the same call repeats at t+61 s (fake clock)
    THEN a new request.
  - R2.2 WHEN the response has `Vary: Accept-Language` and the second call
    sends another `Accept-Language` THEN a new request.
  - R2.3 WHEN the response is 503 with `max-age=60` THEN the next call
    requests again.
  - R2.4 WHEN the response is `private` THEN it is kept only in that client
    instance or in a cache the caller injected for the same user (never in a
    static map), and cleared by its owner: `close()` for a cache the client
    created, the caller's `clear()` for an injected one.
  - R2.5 WHEN the cache is in `shared` mode and the response is `private`
    THEN it is not stored, and a caller that joined the same in-flight
    request sends its own request.
  - R2.6 WHEN the response has `Vary: *` THEN it is not stored.
- R3 `YouVersionHttpClient` SHALL expose response headers to callers
  through `getJsonResponse` (decided 2026-12-09); `getJson` keeps its
  signature.
  - R3.1 WHEN the response has `Cache-Control: max-age=60` and `Age: 10`
    THEN `getJsonResponse(...).headers['cache-control']` is `max-age=60` and
    `age` is `10`.
- R5 `YouVersionContentClient.getPassageWithLifetime` SHALL return the
  passage with `expiresAt` = time received + lifetime from R1, or `null` when
  the response was not stored.
  - R5.1 WHEN `max-age=100`, `Age: 40`, fake clock at T THEN `expiresAt` is
    T + 60 s.
  - R5.2 WHEN there is no `max-age` THEN `expiresAt` is `null`.
- R4 README/DECISIONS: Dart has no automatic HTTP cache (unlike Kotlin/Swift/
  React per the guide); apps that add one must follow R1/R2.

## Parity sweep against official SDKs/API, 2026-11-08 to 2026-12-08 (registered 2026-12-08)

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
