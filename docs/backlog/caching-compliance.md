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
