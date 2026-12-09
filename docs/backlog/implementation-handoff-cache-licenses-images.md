# Implementation handoff: response cache, Licenses API, verse images (designed 2026-12-09)

> Status: 📐 designed, not started | Covers the specs in
> [`caching-compliance.md`](caching-compliance.md),
> [`licenses-api-client.md`](licenses-api-client.md) and
> [`verse-images-gaps.md`](verse-images-gaps.md) (all VALID, owner decisions
> 2026-12-08/09), plus the `bible_with_me` side (its `docs/BACKLOG.md` §
> "Conformidade com o guia de cache…", § "Imagens de versículo…", § "Folha de
> ações do versículo…" R5, ADR 0002 Emenda 2). Decision record:
> [`docs/DECISIONS.md` § 2026-12-09](../DECISIONS.md#2026-12-09-response-cache-follows-cache-control-design).
> Code baseline: `origin/master` = tag `v0.4.0-alpha.2` (`97df3ce`); every
> claim about code below was read there with `git show`/`git grep` on
> 2026-12-09.

## 1. Decisions (one line each)

| # | Decision | Why |
|---|---|---|
| D1 | The SDK owns the response cache: in memory, one instance per client by default, never static. | The guide says the Kotlin/React/Swift SDKs cache themselves; apps should not need a second cache. |
| D2 | One shared helper `YouVersionResponseCache` replaces the two copies of `_dedupedCached` (content, languages) and serves images and licenses. | Reuse: 2 copies today, 4 callers after this work. |
| D3 | Cache key = full request URL (path + query, as sent) + values of the request headers named in the response `Vary`; `Vary: *` is never stored. | Guide rule; a URL key also covers every `page_token`/`language_ranges[]` without hand-built keys. |
| D4 | A response is stored only when it is 2xx and `contentLifetime` returns a positive duration; errors throw before the cache sees them (5xx never stored). | Guide: no `max-age` means no reuse; never store a 5xx. |
| D5 | `YouVersionHttpClient` gains `getJsonResponse` (body + status + headers); `getJson` stays and delegates. | Additive; no caller of `getJson` breaks. |
| D6 | `defaultContentLifetime` is removed with no deprecation release; `contentLifetime` returns `null` without `max-age`. | Owner decision 2026-12-08 (breaking, next 0.x). The only known consumer (`bible_with_me`) cites the symbol in comments only (grep 2026-12-09), so a deprecation step buys nothing. |
| D7 | `shared: true` mode for server use: `private` responses are never stored, and a caller that joined an in-flight request whose response turns out `private` sends its own request. | Guide: `private` never in a cache other users read; in-flight dedup is a cache too. |
| D8 | On Flutter Web the default cache only deduplicates in-flight requests and stores nothing. | Browsers already cache fetch by the headers, and CORS hides `Age`/`Vary` from Dart (only `Cache-Control` is CORS-safelisted), so a Dart-side store could outlive `max-age - Age`. |
| D9 | The caller can inject a cache (`responseCache:`) to share it across clients of the same user, to fake the clock in tests, or to disable storage. A client clears on `close()` only the cache it created. | Test seam plus one cache per user session in the app. |
| D10 | `YouVersionContentClient.getPassageWithLifetime` returns the passage with its `expiresAt`; nothing else gets a lifetime variant in this round. | The app's license-aware passage file cache (K1) is the only disk cache that needs it; more variants are additive later. |
| D11 | Licenses: `YouVersionLicensesClient.licensesForBible(int)` only; `developer_id`/`all_available`/`content_type` are out of scope. | Spec R2; additive later. |
| D12 | Images: `VerseImageView` lives in `youversion_platform_ui`; `artLanguageRange` lives in core next to the images client. | Spec R2/R4; the app has a private copy (`_VotdArt`) to replace. |
| D13 | SDK: one PR with three commits (cache, licenses, images), then tag `v0.5.0-alpha.1` on all three packages. | Owner rule "fewer PRs, one commit per item"; licenses and images depend on the cache commit, and stacked PRs are not allowed. |

## 2. SDK design

### 2.1 Public API sketch

```dart
// lib/src/http/cache_control.dart (new, exported)
class YouVersionCacheControl {
  factory YouVersionCacheControl.parse(String? header);
  final int? maxAge;          // null when absent or not a number
  final bool isPublic, isPrivate, noStore, noCache;
  /// max-age minus Age, clamped at zero; null = do not reuse
  /// (no header, no max-age, no-store, no-cache).
  Duration? lifetime({String? age});
}

// lib/src/content/content_lifetime.dart (kept; defaultContentLifetime deleted)
Duration? contentLifetime({String? cacheControl, String? age}) =>
    YouVersionCacheControl.parse(cacheControl).lifetime(age: age);

// lib/src/http/youversion_http_response.dart (new, exported)
class YouVersionJsonResponse {
  final int statusCode;
  final Map<String, dynamic> body;      // {} for an empty body (204)
  final Map<String, String> headers;    // lower-case names, as package:http gives them
  YouVersionCacheControl get cacheControl;
  String? get age;
  List<String> get vary;                // lower-case names; ['*'] kept as is
}

// YouVersionHttpClient (additive)
Future<YouVersionJsonResponse> getJsonResponse(Uri uri, {
  Map<String, String>? headers,
  YouVersionErrorReason Function(int statusCode)? reasonForStatus,
});

// lib/src/http/youversion_response_cache.dart (new, exported)
class YouVersionResponseCache {
  YouVersionResponseCache({
    DateTime Function()? clock,   // default DateTime.now
    bool shared = false,          // D7
    bool storeResults = true,     // false = in-flight dedup only (D8)
    int maxEntries = 256,         // oldest entry evicted first
  });
  /// Web: storeResults false; elsewhere: true.
  factory YouVersionResponseCache.forPlatform({DateTime Function()? clock});

  Future<YouVersionCached<T>> fetch<T>({
    required Uri uri,
    required Map<String, String> requestHeaders,
    required Future<YouVersionJsonResponse> Function() send,
    required T Function(Map<String, dynamic> body) decode,
  });
  void clear();
}

class YouVersionCached<T> {
  final T value;
  final DateTime? expiresAt;   // null = may not be reused or persisted
  final bool isPrivate;
}

// Client constructors (content, languages, images, licenses) gain:
//   YouVersionResponseCache? responseCache,
// default: YouVersionResponseCache.forPlatform(); close() clears it only if
// the client created it (D9).

// YouVersionContentClient (additive, D10)
Future<YouVersionCached<BiblePassage>> getPassageWithLifetime({
  required int bibleId, required String passageId,
  String format = 'html', bool includeHeadings = true, bool includeNotes = true,
});
// getPassage(...) => (await getPassageWithLifetime(...)).value

// lib/src/licenses/models/youversion_license.dart (new, exported)
class YouVersionLicense {
  final int id;
  final String name;
  final int version;
  final String organizationId;
  final String html;
  final List<int> bibleIds;
  final Map<String, int> contentTypes;  // unknown keys kept
  final String uri;
  final DateTime? agreedAt;             // agreed_dt, UTC
  final String? yvpUserId;
  factory YouVersionLicense.fromJson(Map<String, dynamic> json);
}

// lib/src/licenses/api/youversion_licenses_client.dart (new, exported)
class YouVersionLicensesClient {
  YouVersionLicensesClient({required String appKey, String? installationId,
      Uri? baseUri, YouVersionHttpClient? httpClient,
      YouVersionResponseCache? responseCache});
  /// GET /v1/licenses?bible_id=. 204 -> []. Order of `data` kept.
  Future<List<YouVersionLicense>> licensesForBible(int bibleId);
  void close();
}

// lib/src/images/art_language.dart (new, exported)
String artLanguageRange(String languageTag);

// youversion_platform_ui: lib/src/widgets/verse_image_view.dart (new, exported)
class VerseImageView extends StatelessWidget {
  const VerseImageView({super.key, required this.image,
      this.size = VerseImageSize.card, this.semanticLabel,
      this.showAttribution = true, this.errorBuilder,
      this.brandingOverlay = false});
}
```

Names are final unless the owner vetoes them at PR review (spec C3 left
`getJsonWithHeaders` "or equivalent" open; `getJsonResponse` was chosen
because it returns a response object, not a pair).

### 2.2 Cache algorithm

`fetch(uri, requestHeaders, send, decode)`:

1. `now = clock()`. Look up stored entries for `uri.toString()`. Drop expired
   ones (`!now.isBefore(expiresAt)`). An entry matches when, for every name in
   its stored `Vary` list, the request header value (case-insensitive name)
   equals the stored value (absent == absent). Hit: return
   `YouVersionCached(decode(entry.body), entry.expiresAt, entry.isPrivate)`.
   The body is stored as the decoded JSON map and decoded on each hit (models
   are immutable; one URL always decodes to one type).
2. In-flight key = `uri.toString()` + request headers sorted by lower-case
   name. If a request with that key is in flight, await it. In `shared` mode,
   if its response is `private`, send a new request instead (D7).
3. Otherwise call `send()` and register the future before the first `await`
   (same single-thread reasoning as the 2026-08-25 entry in `DECISIONS.md`).
   On error: remove from in-flight, rethrow, store nothing.
4. On success: `lifetime = response.cacheControl.lifetime(age: response.age)`.
   Store when `storeResults && lifetime != null && lifetime > 0 &&
   !vary.contains('*') && !(shared && isPrivate)`. `expiresAt = receivedAt +
   lifetime`, where `receivedAt` is `clock()` when the response arrived. When
   not stored, `expiresAt` is `null` in the returned value (so the app never
   persists what the SDK would not reuse).
5. Evict the oldest entry when `maxEntries` is exceeded.

Notes: `no-cache` is treated as "do not reuse" (no revalidation with
`ETag`/`If-None-Match` in this round; the guide only asks to not reuse).
`Expires`/`Date` stay ignored. A `public` response with `max-age` is stored in
both modes.

### 2.3 Who calls what

```mermaid
flowchart LR
  subgraph app["bible_with_me (Flutter app)"]
    LFC["LocalFirstContentClient 🟡"]
    FPC["FilePassageCache K1 🟡 (off)"]
    REG["ApiLicenseRegistry 📝"]
    ART["verse art in action sheet 📝"]
  end
  subgraph core["youversion_platform_core"]
    HTTP["YouVersionHttpClient ✅ + getJsonResponse 📝"]
    RC["YouVersionResponseCache 📝"]
    CC["YouVersionContentClient ✅"]
    LC["YouVersionLicensesClient 📝"]
    IC["YouVersionImagesClient ✅"]
    LANG["YouVersionLanguagesClient ✅"]
  end
  subgraph ui["youversion_platform_ui"]
    VIV["VerseImageView 📝"]
  end
  LFC --> CC
  LFC -. expiresAt .-> FPC
  REG -.-> LC
  ART -.-> IC
  ART -.-> VIV
  CC -.-> RC
  LANG -.-> RC
  IC -.-> RC
  LC -.-> RC
  RC -.-> HTTP
  CC --> HTTP
  IC --> HTTP
  LANG --> HTTP
```

✅ exists at the tag, 🟡 exists and changes, 📝 designed here. Dashed = does not exist yet.
`app`, `core` and `ui` are separate packages; the two SDK packages ship in
the same tag.

### 2.4 Blast radius (graph-mapping by `git grep origin/master` and `grep` in the app, 2026-12-09)

| Changed symbol | Dependents found | Effect |
|---|---|---|
| `defaultContentLifetime` | core `content_lifetime.dart`, `test/content_lifetime_test.dart`, core `CHANGELOG.md`; app: comments only in `lib/core/passage_cache/file_passage_cache.dart` | compile break only in the SDK's own test (updated in PR) |
| `contentLifetime` semantics | same test; no caller in app code | returns `null` instead of 7 days without `max-age` |
| `_dedupedCached` (content, languages) | private; tests in `youversion_content_client_test.dart`, `youversion_languages_client_test.dart` | tests that expect "second call = 0 requests" need a `max-age` header in the fake response |
| `YouVersionContentClient` new method | app `LocalFirstContentClient implements YouVersionContentClient` (must add the override); 5 app test fakes use `noSuchMethod` (unaffected) | app PR adds 1 override |
| `YouVersionImagesClient` behaviour | app `votd_page.dart`, `home_page.dart`, `app_router.dart`, `home_menu.dart`, `bible_with_me_app.dart` (construct it with defaults) | repeat calls within `max-age` stop hitting the network |
| `VerseImage.fromJson` | images client, search models | `attribution` null/missing -> `''` |

`youversion_platform_reader` receives a `YouVersionContentClient`
(`bible_reader.dart:42`, `bible_reader_controller.dart:28`) and calls it, but
does not implement it; its tests that count requests may need a `max-age`
header in the fake. Its gate runs because it depends on core by path.

## 3. Test plan (fakes only: `MockClient`, injected clock; no network)

| File | Scenarios |
|---|---|
| `test/cache_control_test.dart` (new) | parse `public`, `private, max-age=60`, quoted `max-age="120"`, `max-age=abc` -> `maxAge == null`; `lifetime`: C R1.1, R1.2, R1.3, `no-store`/`no-cache` -> `null` |
| `test/content_lifetime_test.dart` | existing 4 tests kept; the 3 `defaultContentLifetime` expectations become `isNull` (R1.1, R1.3) |
| `test/youversion_http_client_test.dart` | `getJsonResponse` returns lower-case headers and `{}` on 204; `getJson` unchanged; 429 still `rateLimited` + `retryAfter` |
| `test/youversion_response_cache_test.dart` (new) | C R2.1 (t+61 s new request), R2.2 (Vary + different `Accept-Language`), R2.3 (503 with `max-age=60` -> next call requests), `Vary: *` not stored, no `max-age` not stored, concurrent identical calls -> 1 request, error not stored and joiners all get the error, `shared` mode: `private` not stored and joiner re-sends, `storeResults: false` dedups but never stores, eviction at `maxEntries`, `expiresAt == null` when not stored |
| `test/youversion_content_client_test.dart` | existing dedup tests get `cache-control: max-age=…`; new: no header -> every call requests (C R1 via client); `getPassageWithLifetime` `expiresAt` = clock + (max-age - Age); `close()` clears an owned cache and leaves an injected one |
| `test/youversion_languages_client_test.dart` | same adjustments as content |
| `test/youversion_licenses_client_test.dart` (new) | L R1.1, R2.1, R2.2, R2.3 (401, 403, 503, 429 with `retry-after: 600`), R3.1 (`max-age=3600`: t+10 min 0 requests, t+61 min 1), R3.2, concurrent -> 1 request; query is exactly `bible_id=<id>` |
| `test/youversion_license_test.dart` (new) | `agreed_dt` parsed as UTC; unknown `content_types` key kept |
| `test/youversion_images_client_test.dart` | I R1.1, R1.2, R3.1-R3.4 |
| `test/art_language_test.dart` (new) | I R2.1, R2.2, plus `und`/`''` -> `en`, `zh-Hant-HK` -> `zh-HK`, `zh-SG` -> `zh-CN`, `ZH_tw` -> `zh-TW` |
| ui `test/verse_image_view_test.dart` (new) | I R4.1-R4.4 (`flutter_test` makes network images fail, which covers R4.1), R4.5 only if the flag is built |

## 4. App design (`bible_with_me`)

**Cache (K1, K2).** Both disk caches stay off (`kPersistApiContent = false`)
in this round; app spec R4 forbids turning them on before they follow R1.
- K1 `FilePassageCache`: `lifetime`/`defaultLifetime` (30 days, decision of
  2026-11-22, superseded by the owner decision of 2026-12-08 "offline only
  within `max-age`") are removed; `write` takes the `expiresAt` from
  `getPassageWithLifetime` and skips the write when it is `null` (app R2:
  `cacheText` flag **and** `max-age`). `LocalFirstContentClient.getPassage`
  calls `getPassageWithLifetime` for API ids and adds the
  `getPassageWithLifetime` override (local ids: `expiresAt: null`).
- K2 `ContentCache` + `LocalFirstContentClient._cached`: untouched in this
  round (dead in production behind the switch). Turning it on needs either
  lifetime variants for the other 7 content methods in the SDK or retiring
  its API-content path: owner question P-A1 below.
- The duplicate `kPersistApiContent` constants (`content_cache.dart:29` and
  `app_passage_cache_io.dart:17`) become one, kept in `content_cache.dart`
  (reuse rule).
- One `YouVersionResponseCache.forPlatform()` instance is created in
  `bible_with_me_app.dart` and passed to the content, images and licenses
  clients; it is cleared on sign-out (private image responses are per user).

**Licence gate (ADR 0002 Emenda 2).**
- New `lib/core/licensing/api_license_registry.dart`: `ApiLicenseRegistry`
  with `Future<void> resolve(int bibleId)` (calls `licensesForBible`, maps
  each `organizationId` through a new const table `organizationPublishers`
  in `publisher_license.dart`) and `Publisher? publisherFor(int bibleId)`;
  session singleton `ApiLicenseRegistry.session`, cleared never (it holds
  derived decisions, Emenda 2 item 4).
- `resolvePublisher(copyright, {bibleId, overrides, licensed})`: order is
  override by `bibleId` (axis a) > API licence (`licensed`, default the
  session registry) > copyright markers. The 5 existing call sites
  (`local_first_content_client.dart:331`, `bible_footer.dart:42,61,85`,
  `voice_decision_messages.dart:44`) keep their code.
- Trigger: `LocalFirstContentClient.getBible` for an API id (positive) runs
  `registry.resolve(id)` in parallel with the online `getBible` and awaits
  both; any licences error (network, 401, 403, 429, 5xx, parse) is swallowed
  and the copyright fallback applies. Never on chapter open.
- More than one licence with different publishers: the publisher whose flags
  are contained in every other's is used; when none is, the result is `null`
  (blocked). This equals the intersection whenever one exists and is stricter
  otherwise (owner question P-A3).
- `organizationPublishers` ships with the ids that are known; real values per
  publisher are NOT VERIFIED (Emenda 2 consequence), so an empty table means
  every version keeps resolving by copyright, as today.

**Verse art in the action sheet (images item R1, R2; sheet item R5).** Hooks
into the seam of the worktree `bible_with_me-verse-sheet`
(`lib/features/bible_reader/verse_actions/verse_actions_wiring.dart`, the
`image` action and the `ShareVerseImage` typedef; read-only, uncommitted
there on 2026-12-09):
- `VerseActionsWiring` gets `VerseArtLoader? loadArt`
  (`Future<List<VerseImage>> Function({required String passageId, required String languageRange})`),
  default backed by `YouVersionImagesClient.listImages(passageId:,
  languageRanges: [range], pageSize: 12)`.
- SUPERSEDED by P-A4 (2026-12-09): the load starts when Image is tapped, not on selection. Old design: `syncSelection` scheduled the load 300 ms after the selection settles, only
  for one verse or a contiguous range in one chapter; a generation counter
  drops stale results. The sheet never waits for it (sheet R5.3).
- Image tap: art available -> art sheet (`VerseImageView`, `card`; `thumb`
  strip when more than 1; attribution; "Compartilhar" via
  `shareRemoteImage` + `votdImageShareText`, both reused); load in flight ->
  the button shows progress and awaits the same future (no extra request);
  none/error/offline/429 -> `shareVerseAsImage` (local card, current
  behaviour). A failed art download also falls back to the local card.
- 429: `RequestBudget` (`lib/features/search/request_budget.dart`) blocks new
  art loads until `retryAfter`; move it to `lib/core/` in the same commit if
  it is used outside search.
- "Momentos relacionados" shows the thumbnails only when the art already came.
- VOTD: `votdImageRangeAttempts` becomes one attempt with
  `artLanguageRange(bible language)` (A1, R3); `_VotdArt` is replaced by
  `VerseImageView` (R6), `semanticLabel` uses the localized reference (A4).

## 5. HANDOFF

```
HANDOFF @architect → @frontend-dev   (SDK repo agent: developer)
ITEM: youversion-platform-sdk-dart/docs/backlog/implementation-handoff-cache-licenses-images.md
      (specs: caching-compliance.md, licenses-api-client.md, verse-images-gaps.md;
       app: bible_with_me/docs/BACKLOG.md § Conformidade com o guia de cache, § Imagens de versículo, ADR 0002 Emenda 2)
SCOPE: SDK PR (branch from origin/master): core lib/src/http/{cache_control,youversion_http_response,youversion_response_cache}.dart (new),
       youversion_http_client.dart, content/content_lifetime.dart, content/api/youversion_content_client.dart,
       languages/api/…, images/api/…, images/models/verse_image.dart, images/art_language.dart (new), licenses/** (new),
       youversion_platform_core.dart exports, tests in §3; ui lib/src/widgets/verse_image_view.dart (new) + export + test;
       CHANGELOG.md (core, ui, reader), pubspec versions, docs/DECISIONS.md (finalize the 2026-12-09 entry), README cache note (C R4).
       App PR-1 (after the tag): pubspec ref, file_passage_cache.dart, local_first_content_client.dart, content_cache.dart,
       app_passage_cache_io.dart, bible_with_me_app.dart, licensing/{publisher_license,api_license_registry}.dart, tests.
       App PR-2 (after feat/verse-action-sheet merges): verse_actions/*, features/home/{votd_page,votd_fallback}.dart, arb, tests.
OUT: notes API, highlights, colour-blind item, P1-P11 parity rows, search images, overlay by default, disk cache of
     image/licence responses, K2 lifetime variants, turning kPersistApiContent on, the worktrees bar-jump/verse-sheet.
CONTRACT: getJson unchanged; + getJsonResponse; - defaultContentLifetime (BREAKING); contentLifetime null without max-age;
          + YouVersionResponseCache/YouVersionCached/YouVersionCacheControl/YouVersionJsonResponse; + responseCache: ctor param;
          + getPassageWithLifetime; + YouVersionLicensesClient/YouVersionLicense; + artLanguageRange; + VerseImageView.
SCENARIOS: caching C R1.1-R1.4, R2.1-R2.4; licenses R1.1, R2.1-R2.3, R3.1-R3.2; images R1.1-R1.2, R2.1-R2.3, R3.1-R3.4, R4.1-R4.5;
           app cache R1.1-R1.2, R2, R4; images app R1.1-R1.6, R2.1-R2.3, R3.1-R3.2, R5.1; sheet R5.1-R5.3; Emenda 2 tests.
RISKS: content without max-age now refetches (more requests, 429); web hides Age/Vary (D8); app implements
       YouVersionContentClient (1 override); Cache-Control of /v1/licenses and content NOT VERIFIED.
DECISIONS: D1-D13 in §1; owner decisions 2026-12-08/09 in the specs.
OPEN: P-A1..P-A5 (§6). None blocks the SDK PR.
SKILLS: test-strategy, resilience-patterns, api-change-review, reuse-before-create, flutter-design-system + a11y-audit (VerseImageView, art sheet),
        ux-copy-ptbr (app strings), release-checklist (tag), token-optimization.
ORDER: SDK PR (commit 1 cache+breaking, 2 licenses, 3 images) → owner merge → tag v0.5.0-alpha.1 → app PR-1 → app PR-2.
ENVIRONMENT: shell available; gates below; no live API call without owner OK.
```

**Gates (run in each touched package, show real output):**
- SDK core: `cd packages/youversion_platform_core && dart analyze && dart test`
  (`CONTRIBUTING.md`).
- SDK ui and reader: `flutter analyze && flutter test` in each
  (`.claude/agents/developer.md`).
- SDK publish check before the tag: `dart pub publish --dry-run` in core and
  ui (no real publish without explicit owner OK).
- App: `flutter analyze` without new warnings and `flutter test` of the
  touched tests, plus the app check that it opens in Chrome for PR-2 (UI).

**Task list (acceptance = the scenarios named):**
1. SDK commit 1, cache: `YouVersionCacheControl`, `YouVersionJsonResponse`,
   `getJsonResponse`, `YouVersionResponseCache`, content and languages
   migrated (delete both `_dedupedCached`), `getPassageWithLifetime`,
   `defaultContentLifetime` removed, CHANGELOG "Breaking" + migration note,
   README note. Accept: C R1.x, R2.x, R3; tests in §3 rows 1-6.
2. SDK commit 2, licenses: models + client + export + CHANGELOG. Accept: L R1-R3.
3. SDK commit 3, images: tolerant `attribution`, `artLanguageRange`, images
   client on the cache, `VerseImageView`, CHANGELOG core+ui, DECISIONS images
   entry (I R5). Accept: I R1-R5.
4. Versions `0.5.0-alpha.1` in the three pubspecs; tag after merge (owner).
5. App PR-1: ref bump to the tag commit, K1 per §4, one `kPersistApiContent`,
   shared response cache, licence registry. Accept: app cache R1.1, R1.2, R2;
   Emenda 2 tests (known licence resolves without copyright; API failure ->
   copyright; 204 -> copyright; two licences; chapter open makes 0
   `/v1/licenses` calls).
6. App PR-2: art in the action sheet and VOTD per §4. Accept: images app R1.1-
   R1.6, R2.1-R2.3, R3.1, R5.1; sheet R5.1-R5.3; budget test "open chapter makes
   0 `/v1/images` calls".

**CHANGELOG migration note (core, text to adapt):** "Breaking:
`defaultContentLifetime` was removed. `contentLifetime` now returns `null`
when the response has no `Cache-Control` or no `max-age`; treat `null` as
'do not reuse'. The content and languages clients keep completed responses
only while `max-age - Age` allows, so a response without `max-age` is fetched
again on the next call."

## 6. Open questions for the owner (none blocks the SDK PR)

- P-A1: K2 (`ContentCache` for API content): retire its API path, or add
  lifetime variants for the other 7 content methods in a later SDK minor?
  Recommendation: retire (K1 covers offline text; the SDK memory cache covers
  the session). Until decided, K2 stays off.
- P-A2 (DECIDED 2026-12-09: owner believed `organizationPublishers` was already filled; NOT FOUND in the app code 2026-12-09, the table is created by the app PR, empty ids fall back to copyright matching; source of the ids still open): who collects the real `organization_id` per publisher, and how
  (1 `/v1/licenses?bible_id=` call per Bible already used, with the App Key,
  never a sweep; see the YouVersion rate-limit incident of 2026-11-23)?
- P-A3 (DECIDED 2026-12-09: block, as designed): two licences with no publisher whose flags fit inside the others:
  block (designed) or build the flag intersection per use?
- P-A4 (DECIDED 2026-12-09: load only when Image is tapped, with a loading state on the button; overrides the 300 ms settle design at line ~304; cache by max-age): art load timing: on selection settle (designed, follows the spec) or
  only on tapping Image (fewer calls, art appears after a short wait)?
- P-A5: `youVersionSdkVersion` is `'0.2.0'` in `youversion_sdk_headers.dart`
  while the pubspec is `0.4.0-alpha.2`: bump it with the tag?

## 7. Not verified

- The `Cache-Control`, `Age` and `Vary` that `/v1/licenses`, `/v1/bibles/…`
  (passages, index, bibles) and `/v1/languages` really send. Images are
  `private` per the guide (not re-checked live). Needs 1 call per endpoint
  with the App Key, with owner OK.
- Whether `api.youversion.com` lists `Age`/`Vary` in
  `Access-Control-Expose-Headers` (D8 assumes it does not).
- Whether `/v1/images?passage_id=` accepts a verse range and in which form
  (`JHN.3.16-JHN.3.18` assumed, same as passages).
- Whether App Key auth alone answers `/v1/licenses?bible_id=` (reference
  implies yes).
- Whether the official SDKs still default to 7 days (ADR 0020 claim); the
  guide wins either way.

## 8. Findings registered with this design

- Split defect in this folder: `caching-compliance.md`, `parity-sweep-2026-12-08.md`,
  `owner-decisions-2026-12-08.md`, `verse-images-gaps.md` and `notes-api.md`
  each also carry a full copy of the next item (from commit `ed3543b`). The
  status updated here lives only in each item's own file; the copies are
  stale. Fix: delete the trailing copied section of each file (owner OK, it
  removes text written in an earlier session).
- `youVersionSdkVersion` stale (P-A5).
