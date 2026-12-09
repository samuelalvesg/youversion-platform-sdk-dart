import '../../http/youversion_exception.dart';
import '../../http/youversion_http_client.dart';
import '../../http/youversion_response_cache.dart';
import '../../http/youversion_sdk_headers.dart';
import '../models/youversion_license.dart';

/// Licenses API (`GET /v1/licenses`) - App Key auth, no sign-in. Contract from
/// developers.youversion.com/api/licenses.
///
/// Responses are reused only while their `Cache-Control: max-age` allows (see
/// [YouVersionResponseCache]).
class YouVersionLicensesClient {
  YouVersionLicensesClient({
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

  Map<String, String> get _headers => youVersionSdkHeaders(appKey: _appKey, installationId: _installationId);

  YouVersionErrorReason _reason(int status) => switch (status) {
        401 => YouVersionErrorReason.missingAuthentication,
        403 => YouVersionErrorReason.notPermitted,
        _ => YouVersionErrorReason.cannotDownload,
      };

  /// Licences that cover [bibleId], in the order the API returns them. No
  /// licence is an empty list (the API answers `204`). A Bible can have more
  /// than one.
  Future<List<YouVersionLicense>> licensesForBible(int bibleId) async {
    final uri = _baseUri.replace(path: '/v1/licenses', queryParameters: {'bible_id': '$bibleId'});
    final cached = await _cache.fetch(
      uri: uri,
      requestHeaders: _headers,
      send: () => _http.getJsonResponse(uri, headers: _headers, reasonForStatus: _reason),
      decode: (json) => (json['data'] as List<dynamic>? ?? const [])
          .map((item) => YouVersionLicense.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
    return cached.value;
  }

  void close() {
    _http.close();
    if (_ownsCache) _cache.clear();
  }
}
