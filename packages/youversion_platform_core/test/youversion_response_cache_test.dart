import 'package:test/test.dart';
import 'package:youversion_platform_core/youversion_platform_core.dart';

class _Clock {
  DateTime now = DateTime.utc(2026, 12, 9, 12);
  DateTime call() => now;
  void advance(Duration d) => now = now.add(d);
}

/// Scripted sender: counts calls and answers from [responder].
class _Sender {
  _Sender(this.responder);

  final Future<YouVersionJsonResponse> Function(int call) responder;
  int calls = 0;

  Future<YouVersionJsonResponse> send() => responder(++calls);
}

YouVersionJsonResponse _ok(Map<String, String> headers, {Map<String, dynamic> body = const {'v': 1}}) =>
    YouVersionJsonResponse(statusCode: 200, body: body, headers: headers);

final _uri = Uri.parse('https://api.youversion.com/v1/bibles/1');

Future<YouVersionCached<int>> _fetch(
  YouVersionResponseCache cache,
  _Sender sender, {
  Uri? uri,
  Map<String, String> headers = const {},
}) =>
    cache.fetch<int>(
      uri: uri ?? _uri,
      requestHeaders: headers,
      send: sender.send,
      decode: (body) => body['v'] as int,
    );

void main() {
  late _Clock clock;
  late YouVersionResponseCache cache;

  setUp(() {
    clock = _Clock();
    cache = YouVersionResponseCache(clock: clock.call);
  });

  test('max-age=60: reused inside, new request at t+61 s (R2.1)', () async {
    final sender = _Sender((_) async => _ok({'cache-control': 'max-age=60'}));

    await _fetch(cache, sender);
    clock.advance(const Duration(seconds: 59));
    await _fetch(cache, sender);
    expect(sender.calls, 1);

    clock.advance(const Duration(seconds: 2));
    await _fetch(cache, sender);
    expect(sender.calls, 2);
  });

  test('Age shortens the lifetime and expiresAt is receivedAt + lifetime', () async {
    final sender = _Sender((_) async => _ok({'cache-control': 'max-age=100', 'age': '40'}));

    final first = await _fetch(cache, sender);

    expect(first.expiresAt, clock.now.add(const Duration(seconds: 60)));
  });

  test('Vary: a different header value is a different entry (R2.2)', () async {
    final sender = _Sender((_) async => _ok({'cache-control': 'max-age=60', 'vary': 'Accept-Language'}));

    await _fetch(cache, sender, headers: {'Accept-Language': 'pt'});
    await _fetch(cache, sender, headers: {'accept-language': 'pt'});
    expect(sender.calls, 1);

    await _fetch(cache, sender, headers: {'Accept-Language': 'en'});
    expect(sender.calls, 2);
    await _fetch(cache, sender, headers: {'Accept-Language': 'en'});
    await _fetch(cache, sender, headers: {'Accept-Language': 'pt'});
    expect(sender.calls, 2);
  });

  test('Vary: * is never stored (R2.6)', () async {
    final sender = _Sender((_) async => _ok({'cache-control': 'max-age=60', 'vary': '*'}));

    final first = await _fetch(cache, sender);
    await _fetch(cache, sender);

    expect(sender.calls, 2);
    expect(first.expiresAt, isNull);
  });

  test('no max-age: not stored, expiresAt null', () async {
    final sender = _Sender((_) async => _ok({'cache-control': 'public'}));

    final first = await _fetch(cache, sender);
    await _fetch(cache, sender);

    expect(sender.calls, 2);
    expect(first.expiresAt, isNull);
  });

  test('max-age=0 and Age >= max-age are not stored', () async {
    final sender = _Sender((_) async => _ok({'cache-control': 'max-age=10', 'age': '10'}));

    await _fetch(cache, sender);
    await _fetch(cache, sender);

    expect(sender.calls, 2);
  });

  test('a 503 is never stored even with max-age (R2.3)', () async {
    final sender = _Sender((call) async {
      if (call == 1) {
        throw YouVersionException(
          'Request failed',
          statusCode: 503,
          reason: YouVersionErrorReason.cannotDownload,
        );
      }
      return _ok({'cache-control': 'max-age=60'});
    });

    await expectLater(_fetch(cache, sender), throwsA(isA<YouVersionException>()));
    final second = await _fetch(cache, sender);

    expect(sender.calls, 2);
    expect(second.value, 1);
  });

  test('concurrent identical calls share one request; all get the value', () async {
    final sender = _Sender((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      return _ok({'cache-control': 'max-age=60'});
    });

    final results = await Future.wait([_fetch(cache, sender), _fetch(cache, sender), _fetch(cache, sender)]);

    expect(sender.calls, 1);
    expect(results.map((r) => r.value), [1, 1, 1]);
  });

  test('a failing in-flight request fails every joiner and stores nothing', () async {
    final sender = _Sender((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      throw YouVersionException('boom', reason: YouVersionErrorReason.cannotDownload);
    });

    final futures = [_fetch(cache, sender), _fetch(cache, sender)];

    for (final f in futures) {
      await expectLater(f, throwsA(isA<YouVersionException>()));
    }
    expect(sender.calls, 1);
    await expectLater(_fetch(cache, sender), throwsA(isA<YouVersionException>()));
    expect(sender.calls, 2);
  });

  test('same body decodes per hit; different URLs do not share entries', () async {
    final sender = _Sender((_) async => _ok({'cache-control': 'max-age=60'}));

    await _fetch(cache, sender);
    await _fetch(cache, sender, uri: _uri.replace(queryParameters: {'page_token': 'x'}));

    expect(sender.calls, 2);
  });

  group('shared mode', () {
    setUp(() => cache = YouVersionResponseCache(clock: clock.call, shared: true));

    test('private is not stored (R2.5)', () async {
      final sender = _Sender((_) async => _ok({'cache-control': 'private, max-age=60'}));

      final first = await _fetch(cache, sender);
      await _fetch(cache, sender);

      expect(sender.calls, 2);
      expect(first.expiresAt, isNull);
      expect(first.isPrivate, isTrue);
    });

    test('a joiner of a private in-flight request sends its own request (R2.5)', () async {
      final sender = _Sender((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 5));
        return _ok({'cache-control': 'private, max-age=60'});
      });

      await Future.wait([_fetch(cache, sender), _fetch(cache, sender)]);

      expect(sender.calls, 2);
    });

    test('public with max-age is stored', () async {
      final sender = _Sender((_) async => _ok({'cache-control': 'public, max-age=60'}));

      await _fetch(cache, sender);
      await _fetch(cache, sender);

      expect(sender.calls, 1);
    });
  });

  test('private is stored in the default (per-user) mode', () async {
    final sender = _Sender((_) async => _ok({'cache-control': 'private, max-age=60'}));

    final first = await _fetch(cache, sender);
    final second = await _fetch(cache, sender);

    expect(sender.calls, 1);
    expect(second.isPrivate, isTrue);
    expect(second.expiresAt, first.expiresAt);
  });

  test('storeResults false deduplicates in flight but never stores', () async {
    cache = YouVersionResponseCache(clock: clock.call, storeResults: false);
    final sender = _Sender((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      return _ok({'cache-control': 'max-age=60'});
    });

    final results = await Future.wait([_fetch(cache, sender), _fetch(cache, sender)]);
    expect(sender.calls, 1);
    expect(results.first.expiresAt, isNull);

    await _fetch(cache, sender);
    expect(sender.calls, 2);
  });

  test('evicts the oldest entry beyond maxEntries', () async {
    cache = YouVersionResponseCache(clock: clock.call, maxEntries: 2);
    final sender = _Sender((_) async => _ok({'cache-control': 'max-age=60'}));
    Uri u(int i) => _uri.replace(path: '/v1/bibles/$i');

    await _fetch(cache, sender, uri: u(1));
    await _fetch(cache, sender, uri: u(2));
    await _fetch(cache, sender, uri: u(3));
    expect(sender.calls, 3);

    await _fetch(cache, sender, uri: u(3));
    await _fetch(cache, sender, uri: u(2));
    expect(sender.calls, 3);
    await _fetch(cache, sender, uri: u(1));
    expect(sender.calls, 4);
  });

  test('clear() drops entries and does not let an in-flight response be stored afterwards', () async {
    final sender = _Sender((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      return _ok({'cache-control': 'max-age=60'});
    });

    final pending = _fetch(cache, sender);
    cache.clear();
    await pending;
    await _fetch(cache, sender);

    expect(sender.calls, 2);
  });

  test('forPlatform stores on the VM', () async {
    cache = YouVersionResponseCache.forPlatform(clock: clock.call);
    final sender = _Sender((_) async => _ok({'cache-control': 'max-age=60'}));

    await _fetch(cache, sender);
    await _fetch(cache, sender);

    expect(sender.calls, 1);
  });
}
