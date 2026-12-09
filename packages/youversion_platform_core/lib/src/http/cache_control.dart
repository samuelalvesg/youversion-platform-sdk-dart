/// Parsed `Cache-Control` response header (RFC 9111 §5.2), reduced to the
/// directives the SDK cache acts on.
class YouVersionCacheControl {
  const YouVersionCacheControl._({
    required this.maxAge,
    required this.isPublic,
    required this.isPrivate,
    required this.noStore,
    required this.noCache,
  });

  /// Unknown directives are ignored; a missing header is the empty policy.
  factory YouVersionCacheControl.parse(String? header) {
    final directives = <String, String?>{};
    for (final part in (header ?? '').split(',')) {
      final eq = part.indexOf('=');
      final name = (eq == -1 ? part : part.substring(0, eq)).trim().toLowerCase();
      if (name.isNotEmpty) {
        directives[name] = eq == -1 ? null : part.substring(eq + 1).trim();
      }
    }
    return YouVersionCacheControl._(
      maxAge: parseDeltaSeconds(directives['max-age']),
      isPublic: directives.containsKey('public'),
      isPrivate: directives.containsKey('private'),
      noStore: directives.containsKey('no-store'),
      noCache: directives.containsKey('no-cache'),
    );
  }

  /// `max-age` in seconds; `null` when absent or not a number.
  final int? maxAge;
  final bool isPublic;
  final bool isPrivate;
  final bool noStore;
  final bool noCache;

  /// How long the response may still be reused: `max-age` minus [age],
  /// clamped at zero. `null` means "do not reuse" (no `max-age`, `no-store`
  /// or `no-cache`). `Expires` and `Date` are ignored.
  Duration? lifetime({String? age}) {
    final maxAgeSeconds = maxAge;
    if (noStore || noCache || maxAgeSeconds == null) return null;
    final remaining = maxAgeSeconds - (parseDeltaSeconds(age) ?? 0);
    return Duration(seconds: remaining < 0 ? 0 : remaining);
  }

  /// Parses a non-negative integer number of seconds, accepting the
  /// quoted-string argument form (`max-age="3600"`).
  static int? parseDeltaSeconds(String? value) {
    if (value == null) return null;
    var unquoted = value.trim();
    if (unquoted.length >= 2 && unquoted.startsWith('"') && unquoted.endsWith('"')) {
      unquoted = unquoted.substring(1, unquoted.length - 1);
    }
    return RegExp(r'^\d+$').hasMatch(unquoted) ? int.parse(unquoted) : null;
  }
}
