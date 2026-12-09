import 'youversion_http_response.dart';

/// A decoded value with the time until which it may be reused or persisted.
class YouVersionCached<T> {
  const YouVersionCached({required this.value, required this.expiresAt, required this.isPrivate});

  final T value;

  /// `null` means the response may not be reused or persisted.
  final DateTime? expiresAt;

  /// The response carried `Cache-Control: private`.
  final bool isPrivate;
}

/// In-memory response cache that follows `Cache-Control`, `Age` and `Vary`.
///
/// Key: the full request URL plus the request-header values named in the
/// response's `Vary`. A response is stored only while `max-age - Age` is
/// positive; a response without `max-age`, with `no-store`/`no-cache` or with
/// `Vary: *` is never stored. Identical concurrent requests share one call.
///
/// Create one instance per user session: `private` responses are per user.
class YouVersionResponseCache {
  /// [shared] is for servers: `private` responses are never stored and a caller
  /// that joined an in-flight request whose response turns out `private` sends
  /// its own. [storeResults] false only deduplicates in-flight requests.
  YouVersionResponseCache({
    DateTime Function()? clock,
    this.shared = false,
    this.storeResults = true,
    this.maxEntries = 256,
  }) : _clock = clock ?? DateTime.now;

  /// On Flutter Web the browser already caches `fetch` by the response
  /// headers, and CORS hides `Age` and `Vary` from Dart, so a Dart-side store
  /// could outlive what the server allowed: only in-flight dedup there.
  factory YouVersionResponseCache.forPlatform({DateTime Function()? clock}) =>
      YouVersionResponseCache(clock: clock, storeResults: !_isWeb);

  static const bool _isWeb = bool.fromEnvironment('dart.library.js_interop');

  final DateTime Function() _clock;
  final bool shared;
  final bool storeResults;
  final int maxEntries;

  final Map<String, List<_Entry>> _entries = {};
  final List<_Entry> _insertionOrder = [];
  final Map<String, Future<_Fetched>> _inFlight = {};
  int _generation = 0;

  Future<YouVersionCached<T>> fetch<T>({
    required Uri uri,
    required Map<String, String> requestHeaders,
    required Future<YouVersionJsonResponse> Function() send,
    required T Function(Map<String, dynamic> body) decode,
  }) async {
    final url = uri.toString();
    final now = _clock();
    final hit = _lookup(url, requestHeaders, now);
    if (hit != null) {
      return YouVersionCached(value: decode(hit.body), expiresAt: hit.expiresAt, isPrivate: hit.isPrivate);
    }

    final flightKey = _flightKey(url, requestHeaders);
    final joined = _inFlight[flightKey];
    if (joined != null) {
      final fetched = await joined;
      if (shared && fetched.isPrivate) {
        final own = await send();
        return YouVersionCached(
          value: decode(own.body),
          expiresAt: null,
          isPrivate: own.cacheControl.isPrivate,
        );
      }
      return fetched.toCached(decode);
    }

    // Registered before the first await: Dart's single-threaded event loop
    // makes the plain map race-free.
    final pending = _send(url, requestHeaders, send);
    _inFlight[flightKey] = pending;
    try {
      return (await pending).toCached(decode);
    } finally {
      _inFlight.remove(flightKey);
    }
  }

  /// Drops every stored response. A request still in flight is not stored
  /// when it completes.
  void clear() {
    _generation++;
    _entries.clear();
    _insertionOrder.clear();
    _inFlight.clear();
  }

  Future<_Fetched> _send(
    String url,
    Map<String, String> requestHeaders,
    Future<YouVersionJsonResponse> Function() send,
  ) async {
    final generation = _generation;
    final response = await send();
    final receivedAt = _clock();
    final cacheControl = response.cacheControl;
    final lifetime = cacheControl.lifetime(age: response.age);
    final vary = response.vary;
    final isPrivate = cacheControl.isPrivate;

    DateTime? expiresAt;
    if (storeResults &&
        generation == _generation &&
        lifetime != null &&
        lifetime > Duration.zero &&
        !vary.contains('*') &&
        !(shared && isPrivate)) {
      expiresAt = receivedAt.add(lifetime);
      _store(
        _Entry(
          url: url,
          body: response.body,
          varyValues: {for (final name in vary) name: _headerValue(requestHeaders, name)},
          expiresAt: expiresAt,
          isPrivate: isPrivate,
        ),
      );
    }
    return _Fetched(body: response.body, expiresAt: expiresAt, isPrivate: isPrivate);
  }

  _Entry? _lookup(String url, Map<String, String> requestHeaders, DateTime now) {
    final candidates = _entries[url];
    if (candidates == null) return null;
    candidates.removeWhere((entry) {
      final expired = !now.isBefore(entry.expiresAt);
      if (expired) _insertionOrder.remove(entry);
      return expired;
    });
    if (candidates.isEmpty) {
      _entries.remove(url);
      return null;
    }
    for (final entry in candidates) {
      final matches = entry.varyValues.entries.every((v) => _headerValue(requestHeaders, v.key) == v.value);
      if (matches) return entry;
    }
    return null;
  }

  void _store(_Entry entry) {
    final bucket = _entries.putIfAbsent(entry.url, () => []);
    // Same URL and same Vary values: the new response replaces the old one.
    bucket.removeWhere((old) {
      final same = _sameVary(old.varyValues, entry.varyValues);
      if (same) _insertionOrder.remove(old);
      return same;
    });
    bucket.add(entry);
    _insertionOrder.add(entry);
    while (_insertionOrder.length > maxEntries) {
      final oldest = _insertionOrder.removeAt(0);
      final oldBucket = _entries[oldest.url];
      oldBucket?.remove(oldest);
      if (oldBucket != null && oldBucket.isEmpty) _entries.remove(oldest.url);
    }
  }

  static bool _sameVary(Map<String, String?> a, Map<String, String?> b) =>
      a.length == b.length && a.entries.every((e) => b.containsKey(e.key) && b[e.key] == e.value);

  static String? _headerValue(Map<String, String> headers, String lowerCaseName) {
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == lowerCaseName) return entry.value;
    }
    return null;
  }

  static String _flightKey(String url, Map<String, String> requestHeaders) {
    final names = requestHeaders.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return '$url\n${[for (final name in names) '${name.toLowerCase()}=${requestHeaders[name]}'].join('\n')}';
  }
}

class _Entry {
  const _Entry({
    required this.url,
    required this.body,
    required this.varyValues,
    required this.expiresAt,
    required this.isPrivate,
  });

  final String url;
  final Map<String, dynamic> body;
  final Map<String, String?> varyValues;
  final DateTime expiresAt;
  final bool isPrivate;
}

class _Fetched {
  const _Fetched({required this.body, required this.expiresAt, required this.isPrivate});

  final Map<String, dynamic> body;
  final DateTime? expiresAt;
  final bool isPrivate;

  YouVersionCached<T> toCached<T>(T Function(Map<String, dynamic> body) decode) =>
      YouVersionCached(value: decode(body), expiresAt: expiresAt, isPrivate: isPrivate);
}
