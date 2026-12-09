import '../../http/youversion_exception.dart';
import '../../http/youversion_http_client.dart';
import '../../http/youversion_response_cache.dart';
import '../../http/youversion_sdk_headers.dart';
import '../models/verse_image.dart';

/// Images API (`/v1/images`, `/v1/images/{id}`, `/v1/search-images`) - App Key
/// auth only, no sign-in. Contract from developers.youversion.com/guides/images.
///
/// Responses are `Cache-Control: private` and image ids are minted per
/// response. They are kept in memory only while `max-age` allows, per client
/// (or per injected [YouVersionResponseCache], which should be one per user),
/// never in a `shared` cache. Do not persist image ids.
class YouVersionImagesClient {
  YouVersionImagesClient({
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

  static const maxQueryLength = 100;
  static const maxPageSize = 99;

  final String _appKey;
  final String? _installationId;
  final Uri _baseUri;
  final YouVersionHttpClient _http;
  final YouVersionResponseCache _cache;
  final bool _ownsCache;

  Future<T> _get<T>(Uri uri, T Function(Map<String, dynamic> body) decode) async {
    final cached = await _cache.fetch(
      uri: uri,
      requestHeaders: _headers,
      send: () => _http.getJsonResponse(uri, headers: _headers, reasonForStatus: _reason),
      decode: decode,
    );
    return cached.value;
  }

  Map<String, String> get _headers =>
      youVersionSdkHeaders(appKey: _appKey, installationId: _installationId);

  YouVersionErrorReason _reason(int status) => switch (status) {
        401 => YouVersionErrorReason.missingAuthentication,
        404 => YouVersionErrorReason.notPermitted,
        _ => YouVersionErrorReason.cannotDownload,
      };

  void _checkPageSize(int? pageSize) {
    if (pageSize != null && (pageSize < 1 || pageSize > maxPageSize)) {
      throw ArgumentError.value(pageSize, 'pageSize', 'must be 1-$maxPageSize');
    }
  }

  /// Resolves an image [id] exactly as another endpoint returned it. A
  /// malformed or unknown id answers `404`.
  Future<VerseImage> getImage(String id) async {
    final uri = _baseUri.replace(pathSegments: ['v1', 'images', id]);
    return _get(uri, VerseImage.fromJson);
  }

  /// Full image records, optionally for one [passageId] (a verse or verse
  /// range; chapter ids such as `JHN.3` are not supported) and/or art
  /// language. Regional tags such as `es-MX` have no art here: build the range
  /// with [artLanguageRange] (the client sends [languageRanges] as given).
  /// No match is an empty page (the API answers `204`).
  Future<VerseImagePage> listImages({
    String? passageId,
    List<String>? languageRanges,
    int? pageSize,
    String? pageToken,
  }) async {
    _checkPageSize(pageSize);
    final uri = _baseUri.replace(
      path: '/v1/images',
      queryParameters: {
        if (passageId != null) 'passage_id': [passageId],
        if (languageRanges != null && languageRanges.isNotEmpty)
          'language_ranges[]': languageRanges,
        if (pageSize != null) 'page_size': ['$pageSize'],
        if (pageToken != null) 'page_token': [pageToken],
      },
    );
    return _get(uri, (json) => json.isEmpty ? const VerseImagePage.empty() : VerseImagePage.fromJson(json));
  }

  /// Image references matching [query]; the Bible [bibleId] decides the
  /// language searched. Send the same arguments with each [pageToken]. No
  /// match is an empty page (`204`).
  Future<ImageSearchPage> searchImages({
    required String query,
    required int bibleId,
    int? pageSize,
    String? pageToken,
  }) async {
    if (query.isEmpty || query.length > maxQueryLength) {
      throw ArgumentError.value(
          query, 'query', 'must be 1-$maxQueryLength characters');
    }
    _checkPageSize(pageSize);
    final uri = _baseUri.replace(
      path: '/v1/search-images',
      queryParameters: {
        'query': [query],
        'bible_id': ['$bibleId'],
        if (pageSize != null) 'page_size': ['$pageSize'],
        if (pageToken != null) 'page_token': [pageToken],
      },
    );
    return _get(uri, (json) => json.isEmpty ? const ImageSearchPage.empty() : ImageSearchPage.fromJson(json));
  }

  void close() {
    _http.close();
    if (_ownsCache) _cache.clear();
  }
}
