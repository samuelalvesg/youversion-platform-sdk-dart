import '../http/cache_control.dart';

/// How long a response may be reused, from its HTTP caching headers: `max-age`
/// minus `Age`, clamped at zero. `null` means "do not reuse": no `Cache-Control`,
/// no usable `max-age`, `no-store` or `no-cache`. `Expires` and `Date` are ignored.
Duration? contentLifetime({String? cacheControl, String? age}) =>
    YouVersionCacheControl.parse(cacheControl).lifetime(age: age);
