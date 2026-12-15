# Verse Images — API notes

Source: https://developers.youversion.com/guides/images (read 2026-12-08). Our own summary for SDK work; the official page is the authority.

Header `X-YVP-App-Key`; base `https://api.youversion.com/v1`.

Endpoints:
- `GET /v1/verse-of-the-days/{day}` (and full-year `/v1/verse-of-the-days`, `data` array): add `language_ranges[]` → response gains `image_id` (null when no art / param omitted; still 200). VOTD falls back per range chain (`es-MX` → `es`); `*` = English. 503 "Verse images are temporarily unavailable" when only art lookup fails.
- `GET /v1/search-unified`: now also returns `images: [{id, passage_id}]` (unpaginated); requires `language_ranges[]`.
- `GET /v1/search-images?query&bible_id&page_size(1-99, default 25)&page_token`: paginated `{images:[{id,passage_id}], next_page_token}`; language from bible_id; empty → 200 `images: []`; token bound to same query/bible_id/page_size else 400.
- `GET /v1/images?passage_id&language_ranges[]&page_size&page_token`: full records `{data:[...], total_size (only with passage_id), next_page_token}`; verse or verse range only (no chapter `JHN.3` yet — pass a range); no match → 204 empty body; empty page with token stays 200; regional tags (es-MX, pt-BR, en-US) recognized but no art → strip region (send `pt`, not `pt-BR`); Chinese only regional (zh-CN/zh-TW/zh-HK); `*` = all languages; token bound to filter (page_size may change).
- `GET /v1/images/{image_id}`: full record; unknown → 404 "Image not found".

Image record: `id`, `image_url` (e.g. `https://cdn.youversion.com/images/base/<id>/1280x2276.jpg`), `passage_id` (`JHN.3.16` or `1CO.13.4-8`, same format as passages API), `attribution` (e.g. "© YouVersion", may be empty; showing it is optional), `language_tag` (BCP 47), `width`, `height`, `aspect_ratio` (3 decimals; reserve layout space).

Sizes: query `size=thumb` (320 px) | `card` (1200 px) | `full` (≤2048, default when omitted); preserve existing query params; invalid/duplicated → 400 plain text. Use thumb in grids, card in detail.

Language: `language_ranges[]` ordered (RFC 4647 basic); resolution picks a LANGUAGE and stops at the first recognized one even if it has no art for that day/passage (no per-item fallback to later ranges).

Caching: API responses are `Cache-Control: private` — per-user/session cache only, only for `max-age`; no max-age → re-request. Image files: honour their own Cache-Control.

Optional branding overlay `https://cdn.youversion.com/branding/bible-app-overlay-white.png` (660 px wide, white; lower third, ~1/3 image width, dark gradient if light; skip on thumbs; decorative, empty alt). Not required.

Errors: 400 (bad passage_id/language_ranges/page_token/size), 401, 404, 422 (missing query/bible_id, missing language_ranges on search-unified, page_size out of range), 429 (honour Retry-After), 502/503 (retry with backoff).

Recipes: VOTD card = VOTD with language_ranges → passage text with user's Bible → if image_id, GET images/{id}, load `card`, optional attribution; search art tab = search-unified images as thumb tiles resolving ids lazily → search-images for more → tap shows card/full and links passage_id into the reader.

SDK guides exist for JS, React, React Native Expo, Kotlin, Swift (`/sdks/<sdk>/guides/images`) — useful references for the Dart SDK API shape.
Alt text: the passage reference (e.g. "1 Corinthians 13:4-8").
