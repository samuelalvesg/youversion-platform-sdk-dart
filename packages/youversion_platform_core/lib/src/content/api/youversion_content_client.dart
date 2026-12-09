import '../../http/youversion_exception.dart';
import '../../http/youversion_http_client.dart';
import '../../http/youversion_response_cache.dart';
import '../../http/youversion_sdk_headers.dart';
import '../models/bible.dart';
import '../models/bible_book.dart';
import '../models/bible_chapter.dart';
import '../models/bible_passage.dart';
import '../models/bible_verse.dart';
import '../models/bible_version_index.dart';
import '../models/collection.dart';

/// Content API client (`/v1/bibles/...`) - Bible text. Authenticates via
/// the static `X-YVP-App-Key` header, no OAuth.
///
/// `versionId` (the parameter named `bibleId` here) is the numeric id of
/// the version on YouVersion (e.g. KJV = 1), not an abbreviation.
///
/// Contract validated against platform-sdk-kotlin, `bibles/api/BiblesEndpoints.kt`.
class YouVersionContentClient {
  YouVersionContentClient({
    required String appKey,
    String? installationId,
    Uri? baseUri,
    YouVersionHttpClient? httpClient,
    YouVersionResponseCache? responseCache,
  })  : _appKey = appKey,
        _installationId = installationId,
        _baseUri = baseUri ?? Uri.parse('https://api.youversion.com'),
        _http = httpClient ?? YouVersionHttpClient(),
        _cache = responseCache ?? YouVersionResponseCache.forPlatform(),
        _ownsCache = responseCache == null;

  final String _appKey;
  final String? _installationId;
  final Uri _baseUri;
  final YouVersionHttpClient _http;

  final YouVersionResponseCache _cache;
  final bool _ownsCache;

  Future<YouVersionCached<T>> _get<T>(Uri uri, T Function(Map<String, dynamic> body) decode) => _cache.fetch(
        uri: uri,
        requestHeaders: _headers,
        send: () => _http.getJsonResponse(uri, headers: _headers, reasonForStatus: _reasonForGet),
        decode: decode,
      );

  Map<String, String> get _headers => youVersionSdkHeaders(appKey: _appKey, installationId: _installationId);

  /// `401` = missing/invalid `X-YVP-App-Key` - confirmed live (an empty or
  /// invalid key returns `401` with an Apigee gateway fault body, distinct
  /// from the app's own `{"message": ...}` `404` shape). Everything else
  /// stays the generic default - no `400`/`406` distinction was observed
  /// live for this API, so none is invented here.
  YouVersionErrorReason _reasonForGet(int status) =>
      status == 401 ? YouVersionErrorReason.missingAuthentication : YouVersionErrorReason.cannotDownload;

  /// Lists Bibles available for the languages in [languageRanges]
  /// (BCP 47, e.g. `['pt', 'en']`). Empty = all languages (`*`).
  ///
  /// [fields] requests a subset of fields (sparse fieldset) - when it has
  /// 1 to 3 items, the server forces `page_size=*` (returns everything on
  /// a single page), the same rule applied by the official SDKs.
  Future<YouVersionCollection<Bible>> listBibles({
    List<String> languageRanges = const [],
    List<String>? fields,
    int? pageSize,
    String? pageToken,
  }) async {
    final uri = _baseUri.replace(
      path: '/v1/bibles',
      queryParameters: {
        'language_ranges[]': languageRanges.isEmpty ? '*' : languageRanges.join(','),
        if (fields != null) 'fields[]': fields,
        if (pageSize != null) 'page_size': '$pageSize',
        if (pageToken != null) 'page_token': pageToken,
      },
    );
    return (await _get(uri, (json) => YouVersionCollection.fromJson(json, Bible.fromJson))).value;
  }

  /// Fetches a Bible by id (basic metadata, no book list - use
  /// [getIndex] for that).
  Future<Bible> getBible(int bibleId) async {
    final uri = _baseUri.replace(path: '/v1/bibles/$bibleId');
    return (await _get(uri, (json) => Bible.fromJson(_unwrap(json)))).value;
  }

  /// Full book → chapter → verse tree for a Bible, in a single call
  /// (`GET /v1/bibles/{id}/index`), including `textDirection` (RTL/LTR).
  Future<BibleVersionIndex> getIndex(int bibleId) async {
    final uri = _baseUri.replace(path: '/v1/bibles/$bibleId/index');
    return (await _get(uri, (json) => BibleVersionIndex.fromJson(_unwrap(json)))).value;
  }

  /// Fetches a passage of text by its USFM id (e.g. `MAT.1.1`, `JHN.3.16-JHN.3.17`).
  ///
  /// [format] is `'html'` or `'text'` (the only two the API documents/
  /// supports - confirmed live against `/v1/bibles/{id}/passages/{id}`;
  /// `'json'` is not a real option despite appearing as a raw string in
  /// Kotlin's own URL-building test, which never asserts the server
  /// actually accepts it - it 404s). `'html'` is what
  /// `youversion_platform_ui`'s `BibleTextView` parses (verse numbers,
  /// words-of-Christ, footnotes); `'text'` drops all of that structure.
  Future<BiblePassage> getPassage({
    required int bibleId,
    required String passageId,
    String format = 'html',
    bool includeHeadings = true,
    bool includeNotes = true,
  }) async {
    final cached = await getPassageWithLifetime(
      bibleId: bibleId,
      passageId: passageId,
      format: format,
      includeHeadings: includeHeadings,
      includeNotes: includeNotes,
    );
    return cached.value;
  }

  /// Like [getPassage], with the time until which the response may be reused
  /// or persisted (`expiresAt`): `max-age - Age` from the response. `null`
  /// means the response carried no usable `max-age` and must not be kept.
  Future<YouVersionCached<BiblePassage>> getPassageWithLifetime({
    required int bibleId,
    required String passageId,
    String format = 'html',
    bool includeHeadings = true,
    bool includeNotes = true,
  }) {
    final uri = _baseUri.replace(
      path: '/v1/bibles/$bibleId/passages/$passageId',
      queryParameters: {
        'format': format,
        'include_headings': '$includeHeadings',
        'include_notes': '$includeNotes',
      },
    );
    return _get(uri, (json) => BiblePassage.fromJson(_unwrap(json)));
  }

  /// Lists the books of a Bible.
  Future<List<BibleBook>> listBooks(int bibleId) async {
    final uri = _baseUri.replace(path: '/v1/bibles/$bibleId/books');
    return (await _get(uri, (json) {
      final items = json['data'] as List<dynamic>? ?? const [];
      return items.map((item) => BibleBook.fromJson(item as Map<String, dynamic>)).toList();
    }))
        .value;
  }

  /// Fetches a single book (USFM, e.g. `MAT`).
  Future<BibleBook> getBook({required int bibleId, required String bookUsfm}) async {
    final uri = _baseUri.replace(path: '/v1/bibles/$bibleId/books/$bookUsfm');
    return (await _get(uri, (json) => BibleBook.fromJson(_unwrap(json)))).value;
  }

  /// Lists the chapters of a book (USFM, e.g. `MAT`).
  Future<List<BibleChapter>> listChapters({
    required int bibleId,
    required String bookUsfm,
  }) async {
    final uri = _baseUri.replace(
      path: '/v1/bibles/$bibleId/books/$bookUsfm/chapters',
    );
    return (await _get(uri, (json) {
      final items = json['data'] as List<dynamic>? ?? const [];
      return items.map((item) => BibleChapter.fromJson(item as Map<String, dynamic>)).toList();
    }))
        .value;
  }

  /// Fetches a single chapter (USFM, e.g. `MAT.1`).
  Future<BibleChapter> getChapter({
    required int bibleId,
    required String bookUsfm,
    required String chapterId,
  }) async {
    final uri = _baseUri.replace(
      path: '/v1/bibles/$bibleId/books/$bookUsfm/chapters/$chapterId',
    );
    return (await _get(uri, (json) => BibleChapter.fromJson(_unwrap(json)))).value;
  }

  /// Lists the verses of a chapter (USFM, e.g. `MAT.1`).
  Future<List<BibleVerse>> listVerses({
    required int bibleId,
    required String bookUsfm,
    required String chapterId,
  }) async {
    final uri = _baseUri.replace(
      path: '/v1/bibles/$bibleId/books/$bookUsfm/chapters/$chapterId/verses',
    );
    return (await _get(uri, (json) {
      final items = json['data'] as List<dynamic>? ?? const [];
      return items.map((item) => BibleVerse.fromJson(item as Map<String, dynamic>)).toList();
    }))
        .value;
  }

  /// Fetches a single verse (USFM, e.g. `MAT.1.1`).
  Future<BibleVerse> getVerse({
    required int bibleId,
    required String bookUsfm,
    required String chapterId,
    required String verseId,
  }) async {
    final uri = _baseUri.replace(
      path: '/v1/bibles/$bibleId/books/$bookUsfm/chapters/$chapterId/verses/$verseId',
    );
    return (await _get(uri, (json) => BibleVerse.fromJson(_unwrap(json)))).value;
  }

  /// Single-item endpoints are wrapped as `{"data": {...}}`, same as
  /// lists - but some return the object directly at the root depending on
  /// the API version. Accepts both forms.
  Map<String, dynamic> _unwrap(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is Map<String, dynamic>) return data;
    return json;
  }

  void close() {
    _http.close();
    if (_ownsCache) _cache.clear();
  }
}
