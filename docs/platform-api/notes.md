# Notes — API notes

Source: the official "Notes APIs" guide on https://developers.youversion.com (read 2026-12-08). Our own summary for SDK work; the official page is the authority.

Auth: `X-YVP-App-Key` + `Authorization: Bearer <user access token>` from the Sign-in APIs; scopes `read_notes` (list/get) and `write_notes` (create/update/delete) requested in the authorize call's `scope`. 403 when the token lacks the scope.

Endpoints (base `https://api.youversion.com/v1`):
- `GET /v1/notes?passage_id&bible_id&page_size(1-99, default 25)&page_token` — newest first; `{data:[Note], next_page_token}`; pages may be short or empty while a token exists → follow until null; keep all params except page_size; empty last page → **204 No Content** (check before parsing).
  - passage_id filter overlaps: verse, range `JHN.3.16-18`, `+` list `JHN.3.16+JHN.3.18`, or chapter `JHN.3`; matches across versions unless `bible_id` given; notes without passage never match bible_id.
- `POST /v1/notes` — body: `request_id` (UUID, required, idempotent: resend same id after timeout returns the existing note), `content` (required), `status` (`private`|`public`, required), optional `title`, `color` (6-digit lowercase hex, no `#`), `passage {bible_id, passage_id}`, `language_tag` (`en`/`en-US`), `tags` (no commas). → 201 with Note.
- `GET /v1/notes/{note_id}` → 200 Note / 404.
- `PATCH /v1/notes/{note_id}` — at least one field; omitted fields unchanged; `null` clears title/color/passage/language_tag/tags; content/status not nullable → 200 / 404.
- `DELETE /v1/notes/{note_id}` → 204 / 404 (also when already deleted).

Passage: at most one per note; single verse, range within one chapter, or `+`-joined verses within one chapter; cannot span chapters (one note per chapter).

Note fields: `id` (string), `title|null`, `content`, `color|null`, `passage|null`, `language_tag|null`, `tags[]`, `status`, `created_dt`, `updated_dt` (ISO 8601 UTC).

Coupling with highlights: a passage note with a `color` makes `GET /v1/highlights` for that chapter include that colour; it changes/disappears when the note is updated/deleted.

Errors: 400 (message names the field: missing request_id/content, bad status, unknown field, `#`/uppercase color, cross-chapter passage, bad filters, page_size, bad token, empty PATCH), 401 (missing/expired token), 403 (scope), 404, 429 (honour Retry-After).
