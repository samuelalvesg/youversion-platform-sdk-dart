# Caching responses — API notes

Source: https://developers.youversion.com/guides/caching (read 2026-12-08). Our own summary for SDK work; the official page is the authority.

- Cache to cut requests (rate limit) and data use, but **caching is not a licence to keep a copy**: publishers license Bible text for display, not download. Do not build your own copy of a Bible, do not download Bibles in bulk, do not store Bible text permanently. Licence agreements and the Platform terms (https://platform.youversion.com/terms) are the authority.
- Follow each response's `Cache-Control`; never hard-code a lifetime (differs per endpoint and can change). No `Cache-Control` or no `max-age` → do not reuse.
  - `max-age=N`: reuse up to N seconds minus `Age` header, then re-request.
  - `public` (or max-age without private): any cache, including a shared server cache.
  - `private`: one user only — device or session, never a cache other users read (signed-in data such as highlights; Images API responses).
  - `no-cache` / `no-store`: do not reuse.
- Key = full URL including query string (`page_token`, `language_ranges[]`…); honour `Vary` (e.g. `Accept-Language`): reuse only when those request headers match.
- Errors: follow their Cache-Control; none → do not reuse; usually `no-store`. **Never store a 5xx**, whatever the headers.
- Browsers cache fetch automatically. Kotlin, React and Swift SDKs cache for you (do not add a second cache). React Native Expo caches only Bible versions/content. JS SDK caches only in a browser. Other HTTP clients (servers) usually do not cache unless configured; image loaders may store everything regardless of headers (Kotlin guide fixes Coil).
- With no HTTP cache, add a caching library or own store, but it must follow Cache-Control and Vary as above.
