# Verse images: close the gaps against the official guide (registered 2026-12-08)

> Status: 📐 designed 2026-12-09, not started (step 3 of the order decided
> 2026-12-08, see `owner-decisions-2026-12-08.md`; design and handoff:
> [`implementation-handoff-cache-licenses-images.md`](implementation-handoff-cache-licenses-images.md)) | Then a tag, then
> `bible_with_me` bumps its git `ref` to that tag (app item:
> `bible_with_me/docs/BACKLOG.md` § "Imagens de versículo"). App use decided:
> Home + verse actions only, no search, no English fallback art, share only;
> so R1, R2, R4 are needed now, R4.5 (overlay) is optional and not used by the app.
> Source: [`docs/platform-api/images.md`](docs/platform-api/images.md) (summary of
> https://developers.youversion.com/guides/images, also read directly 2026-12-08,
> public page, no App Key) + `/api/images` reference + Kotlin/Swift image guides.
> Must follow [`docs/platform-api/caching.md`](docs/platform-api/caching.md).
>
> **Warning:** this local checkout (branch `fix/teste-localizacao-material-ui`,
> upstream gone) is BEHIND `origin/master` = tag `v0.4.0-alpha.2` (`97df3ce`,
> 2026-11-22). Start the work from the tag, not from this branch.

**Already done (checked with `git grep v0.4.0-alpha.2` 2026-12-08; images
landed in `fe9e9d6`, 2026-11-08):** `YouVersionImagesClient` (`getImage`,
`listImages` with `passage_id`/`language_ranges[]`/paging, `searchImages`),
`VerseImage` + `VerseImageSize` + `sizedUrl`, `ImageSearchPage`,
`VerseImagePage` (204 -> empty page), `VerseOfTheDay.imageId`,
`UnifiedSearchResult` with `SearchField.images`, 429 -> `rateLimited` with
`retryAfter`, `VerseImageBranding.overlayUrl`/`overlayWidth` (tag only), and
the client doc saying it keeps no cache of its own (tag only). Tests:
`test/youversion_images_client_test.dart`, `test/verse_image_branding_test.dart`. Official SDKs
shipped the same between Swift 5.6.0 (2026-10-23) and Kotlin 2.8.1
(2026-11-10); nothing new about images in their releases since (Kotlin 3.1.0,
Swift 5.8.0, React 3.2.0, checked with `gh api .../releases`). React core
3.1.0 added a `videos` array to unified search: separate item if wanted.

**Gaps (this item):**
1. `VerseImage.fromJson` casts `attribution` as non-null `String`; the guide
   says "allow for an empty string" and showing it is optional. A missing or
   `null` field would throw.
2. No art-language helper. The `/v1/images` collection returns 204 for
   regional tags (`pt-BR`, `es-MX`) and stops there; Chinese only has
   `zh-CN`/`zh-TW`/`zh-HK`. Kotlin's guide ships `artLanguageRange(locale)`.
3. No in-flight dedup and no `max-age`-bound reuse: responses are
   `Cache-Control: private`; the tag documents "no cache of its own", which
   is compliant but leaves every caller to repeat calls. R3 below is the
   compliant version (depends on the caching item below for header access).
4. No `_ui` widget: every app re-implements aspect-ratio reservation, size
   preset, credit line, overlay and semantics (`bible_with_me` has a private
   `_VotdArt` in `votd_page.dart`).
5. `CHANGELOG.md` at the tag mentions only the overlay and "no cache";
   `docs/DECISIONS.md` says nothing about the Images/Search clients.
6. Error mapping: 400/422/502/503 all fall into `cannotDownload`
   (acceptable; 503 "Verse images are temporarily unavailable" on VOTD is
   documented as art-only failure). Do not add enum values without a live
   repro (same rule as the 400/406 note above).

### Spec

Out of scope: persistent/disk cache (still declined above); the optional
Bible App branding overlay as a default (it may be an opt-in flag, off by
default); downloading/saving bytes (the app's job); `videos`.

**R1 Tolerant record.** `VerseImage.fromJson` SHALL map a missing or `null`
`attribution` to `''`, and SHALL keep throwing `TypeError`/`FormatException`
on a missing `id`/`image_url`.
- R1.1 WHEN the JSON has `"attribution": null` THEN `attribution == ''`.
- R1.2 WHEN `image_url` already has a query (`?v=2`) THEN `sizedUrl(card)`
  keeps `v=2` and adds `size=card` exactly once (existing test covers the
  plain URL only).

**R2 Art language helper.** Core SHALL export a pure function
`artLanguageRange(String languageTag)` (name final at review) that returns the
base language, except Chinese, which maps to `zh-CN` (Hans/CN/SG/default),
`zh-HK` (HK/MO) or `zh-TW` (TW/Hant), and `und`/empty -> `en`.
- R2.1 WHEN `pt-BR` THEN `pt`. WHEN `es-MX` THEN `es`. WHEN `en_US` THEN `en`.
- R2.2 WHEN `zh` or `zh-Hans` THEN `zh-CN`; WHEN `zh-Hant`/`zh-TW` THEN
  `zh-TW`; WHEN `zh-HK`/`yue` THEN `zh-HK` (Kotlin guide rule).
- R2.3 `listImages` doc comment SHALL point to the helper; the client SHALL
  NOT rewrite ranges itself (callers may pass `*`).

**R3 Session cache.** `YouVersionImagesClient` SHALL deduplicate concurrent
identical calls and MAY keep a result in memory only while the response's
`max-age` allows; no `max-age`, `no-store` or `no-cache` -> not kept. Key =
method + every query parameter (page token included). Cleared on `close()`.
Errors are never cached.
- R3.1 WHEN two `getImage('a')` run concurrently THEN one HTTP request.
- R3.2 WHEN the response has `Cache-Control: private, max-age=60` and the same
  call repeats at t+30 s (fake clock) THEN no request; at t+61 s THEN request.
- R3.3 WHEN the response has no `max-age` THEN the repeat call requests again.
- R3.4 WHEN the first call throws THEN the next call requests again.
  (Needs `YouVersionHttpClient` to hand the `Cache-Control` header to the
  caller; how is a design choice for review: the app's passage cache hit the
  same gap, see `bible_with_me/docs/BACKLOG.md` § cache de texto, R3 desvio.)

**R4 `VerseImageView` in `youversion_platform_ui`.** A widget taking a
`VerseImage`, a `VerseImageSize` (default `card`), a nullable `semanticLabel`
and `showAttribution` (default `true`) SHALL: reserve space with
`aspect_ratio` before bytes arrive; load `sizedUrl(size)`; render
`attribution` under the art only when non-empty; collapse to nothing (or an
`errorBuilder` the caller passes) when the image fails; exclude itself from
semantics when `semanticLabel` is `null` (verse text already on screen).
- R4.1 WHEN the network image fails THEN no exception reaches the tree and
  the caller's `errorBuilder` (or `SizedBox.shrink`) is shown.
- R4.2 WHEN `attribution == ''` THEN no empty `Text` is built.
- R4.3 WHEN `semanticLabel` is `'João 3:16'` THEN the image node has that
  label; WHEN `null` THEN `ExcludeSemantics`.
- R4.4 WHEN the widget is laid out with width 300 and `aspectRatio` 0.562
  THEN its image box height is 300 / 0.562 (±1) before any byte loads.
- R4.5 Optional `brandingOverlay: false` by default; WHEN `true` and size is
  not `thumb` THEN the overlay PNG (`VerseImageBranding.overlayUrl`, reused)
  is drawn in the lower third at about 1/3 width with empty semantics.

**R5 Docs.** `CHANGELOG.md` (core, ui) and `docs/DECISIONS.md` SHALL record
the Images/Search clients, the 204 rule, the regional-tag rule and the cache
choice.

Tests: fakes only (`MockClient`, fake clock); no live call. Gates:
`flutter analyze` + `flutter test` in core and ui, then tag.

## Notes API: client, scopes and models (registered 2026-12-08)

> Status: 📝 registered, decided, not started (step 4 of the order decided
> 2026-12-08) | Then a tag, then `bible_with_me` (§ "Notas do YouVersion" in its
> `docs/BACKLOG.md`). App decided: sync local-first, private only, scopes asked
> in context, upload of existing notes with consent, download first (phase A)
> then upload (phase B). So the SDK ships R1-R5 in one tag; the app turns on
> list/get first and create/update/delete later.
> Source: [`docs/platform-api/notes.md`](docs/platform-api/notes.md) (summary of
> the official "Notes APIs" guide, https://developers.youversion.com/notes-apis,
> pasted by the owner 2026-12-08). Same feature shipped in React core 3.1.0
> (2026-11-30), Kotlin 3.1.0 and Swift 5.8.0 (2026-12-02).
> Must follow [`docs/platform-api/caching.md`](docs/platform-api/caching.md).

**What exists (tag `v0.4.0-alpha.2`, checked 2026-12-08):** nothing for
notes. Reusable: `YouVersionHighlightsClient` pattern (`userAccessToken`
per call, 401 -> `missingAuthentication`, 403 -> `notPermitted`),
`YouVersionHttpClient` (`getJson`/`postJson`/`putJson`/`delete`, no
`patch`), 429 -> `rateLimited` + `retryAfter`, `YouVersionHighlightsSyncEngine`
(queue + backoff + 403 handling) as the model for a notes sync engine,
`YouVersionSignIn.refreshToken`. `YouVersionPermission` has no
`read_notes`/`write_notes`; notes are OAuth **scopes** (React
`AuthenticationScopes`), not `requested_permissions` like `highlights`.

**Known upstream quirk (React core 3.2.0 notes, 2026-12-04, not verified
live):** an empty `content` (passage-only "save") is rejected by production
with 400; text-filled notes work.

### Spec

Out of scope: a notes sync engine with persistence (separate item after
this one, modelled on the highlights engine); reader UI (follow-up `_reader`
item: note indicator in `BibleTextView`, as Kotlin's `onNoteIndicatorTap`).

**R1 Models.** `Note` (`id`, `title?`, `content`, `color?`, `passage?`
{`bibleId`, `passageId`}, `languageTag?`, `tags`, `status`
{`private`,`public`}, `createdDt`, `updatedDt` as UTC `DateTime`),
`NotePage` (`notes`, `nextPageToken`, `NotePage.empty()` for 204).
- R1.1 WHEN `passage` is malformed THEN the note is kept with `passage ==
  null` (React behaviour); WHEN one list item is malformed THEN it is skipped
  and the rest plus the token survive.
- R1.2 WHEN `color` is `#FFAA00` on input THEN the client sends `ffaa00`
  (or throws `ArgumentError` before any request; pick one at review).

**R2 Client.** `YouVersionNotesClient` SHALL expose `listNotes({passageId,
bibleId, pageSize, pageToken})`, `getNote(id)`, `createNote(NoteDraft,
{requestId})`, `updateNote(id, NotePatch)`, `deleteNote(id)`, each taking
`userAccessToken`, sending `X-YVP-App-Key` + `Authorization: Bearer`.
- R2.1 WHEN `listNotes` gets 204 THEN `NotePage.empty()`, no JSON parse.
- R2.2 WHEN a page is empty but has `next_page_token` THEN it is returned as
  is (callers keep paging until the token is null); the same filters are
  resent with the token.
- R2.3 WHEN `pageSize` is outside 1-99 THEN `ArgumentError`, no request.
- R2.4 `createNote` SHALL send a `request_id` (UUID v4 generated when the
  caller passes none) and SHALL return it with the result, so a caller that
  times out can resend the SAME id. WHEN the same id is resent THEN the
  existing note comes back (server rule; test with a fake that returns the
  same note twice).
- R2.5 `NotePatch` SHALL distinguish "omit" from "clear" (`null` clears
  title/color/passage/language_tag/tags); `content` and `status` cannot be
  cleared; an empty patch throws `ArgumentError`, no request.
- R2.6 WHEN 403 THEN `notPermitted` (scope missing); 401 ->
  `missingAuthentication`; 404 on delete -> success (already gone, same rule
  as highlights); 400 keeps the server message in the exception.
- R2.7 `YouVersionHttpClient` gains `patchJson`.

**R3 Scopes.** Sign-in SHALL accept `readNotes`/`writeNotes` and put them in
`scope` (not `requested_permissions`); the granted scopes SHALL be readable
from `YouVersionToken.scope`.
- R3.1 WHEN sign-in is called with `{highlights, readNotes, writeNotes}`
  THEN `scope` contains `openid read_notes write_notes` and
  `requested_permissions` contains `highlights`.
- R3.2 Helper `token.hasScope('write_notes')`.

**R4 Token refresh.** The client SHALL NOT refresh tokens itself (same as
highlights; refresh stays with the caller, see "Token storage" decline);
the doc comment says so.

**R5 Cache.** Notes responses are signed-in data: the client SHALL keep no
cache across tokens; any reuse follows the caching item below (private,
`max-age` only).

Tests: `MockClient` fakes for 200/201/204/400/401/403/404/429 and the
idempotent retry; no live call.
