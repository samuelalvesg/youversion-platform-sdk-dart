# Notes API: client, scopes and models (registered 2026-12-08)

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
