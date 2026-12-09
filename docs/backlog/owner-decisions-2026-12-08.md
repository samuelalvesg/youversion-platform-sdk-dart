# Owner decisions 2026-12-08 (images, notes, caching, licenses)

Owner answer "sim, recomendações" (2026-12-08) to every open question of the
four sections above. Recorded in each section; the app side is in
`bible_with_me/docs/BACKLOG.md` § "Decisões do Samuel sobre imagens, notas,
cache e licenças (2026-12-08)" and `bible_with_me/docs/ADR/0002-…` Emenda 2.

**Order:** (1) Caching compliance (C1-C3, removes `defaultContentLifetime`) →
(2) Licenses API (item below) → (3) Verse images gaps → (4) Notes API. One tag
per step that the app needs, or grouped if they land together.

## Licenses API client (registered 2026-12-08)

> Status: 📝 registered, decided, not started (step 2 of the order above).
> Source: https://developers.youversion.com/api/licenses (public reference,
> read 2026-12-08). Parity row P6. Consumer: `bible_with_me` ADR 0002 Emenda 2
> (publisher from the license `organization_id`; copyright-text matching stays
> as fallback when this call fails). Must follow
> [`docs/platform-api/caching.md`](docs/platform-api/caching.md).

**Contract (from the reference):** `GET /v1/licenses` with `bible_id` (int),
`developer_id` (uuid), `all_available` (bool, default false), `content_type`
(e.g. `bible`; unknown -> rejected). `bible_id` + `developer_id` together ->
400. Responses 200 `{data: [License]}`, 204, 401, 403, 503. `License`: `id`
(int), `name`, `version` (int), `organization_id` (uuid), `html`, `bible_ids`
(int[]; only the requested Bible in the `bible_id` form), `content_types`
(map type -> count), `uri`, `agreed_dt` (nullable), `yvp_user_id` (nullable).
A `bible_id` request can return more than one license. Not verified: the
`Cache-Control` these responses carry, and whether App Key auth alone works
for `bible_id` (reference implies yes; `developer_id` needs a matching
developer).

**Reuse:** `YouVersionHttpClient` (+ the header access from Caching C3),
`_dedupedCached` pattern bound to `max-age` (Caching R2), 429 handling.

### Spec

Out of scope: `developer_id`/`all_available` forms (no app need; may be added
later without breaking), rendering `html`.

**R1 Models.** `YouVersionLicense` with the fields above; `agreed_dt` parsed
as UTC `DateTime?`; unknown `content_types` keys kept.
- R1.1 WHEN `agreed_dt` and `yvp_user_id` are `null` THEN parsing succeeds.

**R2 Client.** `YouVersionLicensesClient.licensesForBible(int bibleId)`
SHALL return `List<YouVersionLicense>`.
- R2.1 WHEN 204 THEN empty list.
- R2.2 WHEN two licenses come back THEN both are returned, order kept.
- R2.3 WHEN 401 -> `missingAuthentication`; 403 -> `notPermitted`; 503/5xx ->
  `cannotDownload`; 429 -> `rateLimited` with `retryAfter`.

**R3 Cache.** Same call within the response's `max-age` - `Age` SHALL NOT hit
the network; no `max-age` -> always a request; concurrent identical calls ->
one request; errors never kept.
- R3.1 WHEN `max-age=3600` and a repeat at t+10 min (fake clock) THEN 0
  requests; at t+61 min THEN 1.
- R3.2 WHEN no `Cache-Control` THEN each call requests.

Tests: `MockClient` fakes for 200 (1 and 2 licenses), 204, 401, 403, 429,
503; fake clock for R3. No live call.
