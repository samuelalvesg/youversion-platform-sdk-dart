import 'cache_control.dart';

/// A successful (2xx) JSON response with the headers callers may need.
class YouVersionJsonResponse {
  const YouVersionJsonResponse({
    required this.statusCode,
    required this.body,
    this.headers = const {},
  });

  final int statusCode;

  /// Empty for an empty response body (e.g. `204`).
  final Map<String, dynamic> body;

  /// Header names in lower case.
  final Map<String, String> headers;

  YouVersionCacheControl get cacheControl => YouVersionCacheControl.parse(headers['cache-control']);

  String? get age => headers['age'];

  /// Lower-case header names from `Vary`; `['*']` is kept as is.
  List<String> get vary {
    final header = headers['vary'];
    if (header == null) return const [];
    return [
      for (final name in header.split(','))
        if (name.trim().isNotEmpty) name.trim().toLowerCase(),
    ];
  }
}
