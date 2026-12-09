import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:youversion_platform_core/youversion_platform_core.dart';

Map<String, Object?> _license(int id) => {
      'id': id,
      'name': 'Licence $id',
      'version': 1,
      'organization_id': 'org-$id',
      'html': '<p>x</p>',
      'bible_ids': [111],
      'content_types': {'bible': 1},
      'uri': 'https://example.com/$id',
      'agreed_dt': null,
      'yvp_user_id': null,
    };

http.Response _ok(List<int> ids, {Map<String, String> headers = const {}}) =>
    http.Response(jsonEncode({'data': ids.map(_license).toList()}), 200, headers: headers);

void main() {
  late DateTime now;
  late int calls;
  late http.Request lastRequest;

  YouVersionLicensesClient clientFor(http.Response Function(int call) respond) {
    return YouVersionLicensesClient(
      appKey: 'my-app-key',
      httpClient: YouVersionHttpClient(
        client: MockClient((request) async {
          calls++;
          lastRequest = request;
          return respond(calls);
        }),
      ),
      responseCache: YouVersionResponseCache(clock: () => now),
    );
  }

  setUp(() {
    now = DateTime.utc(2026, 12, 9, 12);
    calls = 0;
  });

  test('sends exactly bible_id and the app key; decodes one licence', () async {
    final licenses = await clientFor((_) => _ok([1])).licensesForBible(111);

    expect(lastRequest.url.path, '/v1/licenses');
    expect(lastRequest.url.query, 'bible_id=111');
    expect(lastRequest.headers['X-YVP-App-Key'], 'my-app-key');
    expect(licenses.single.id, 1);
  });

  test('two licences are returned in the API order (R2.2)', () async {
    final licenses = await clientFor((_) => _ok([9, 4])).licensesForBible(111);

    expect(licenses.map((l) => l.id), [9, 4]);
  });

  test('204 is an empty list (R2.1)', () async {
    final licenses = await clientFor((_) => http.Response('', 204)).licensesForBible(111);

    expect(licenses, isEmpty);
  });

  group('errors (R2.3)', () {
    Future<YouVersionException> failure(http.Response response) async {
      final client = clientFor((_) => response);
      try {
        await client.licensesForBible(111);
      } on YouVersionException catch (e) {
        return e;
      }
      fail('expected a YouVersionException');
    }

    test('401 -> missingAuthentication', () async {
      expect((await failure(http.Response('', 401))).reason, YouVersionErrorReason.missingAuthentication);
    });

    test('403 -> notPermitted', () async {
      expect((await failure(http.Response('', 403))).reason, YouVersionErrorReason.notPermitted);
    });

    test('503 -> cannotDownload', () async {
      expect((await failure(http.Response('', 503))).reason, YouVersionErrorReason.cannotDownload);
    });

    test('429 -> rateLimited with retryAfter', () async {
      final e = await failure(http.Response('', 429, headers: {'retry-after': '600'}));

      expect(e.reason, YouVersionErrorReason.rateLimited);
      expect(e.retryAfter, const Duration(seconds: 600));
    });

    test('an error is never cached', () async {
      final client = clientFor((call) => call == 1 ? http.Response('', 503) : _ok([1]));

      await expectLater(client.licensesForBible(111), throwsA(isA<YouVersionException>()));
      expect(await client.licensesForBible(111), hasLength(1));
      expect(calls, 2);
    });
  });

  group('cache (R3)', () {
    test('max-age=3600: no request at t+10 min, one at t+61 min (R3.1)', () async {
      final client = clientFor((_) => _ok([1], headers: {'cache-control': 'max-age=3600'}));

      await client.licensesForBible(111);
      now = now.add(const Duration(minutes: 10));
      await client.licensesForBible(111);
      expect(calls, 1);

      now = now.add(const Duration(minutes: 51));
      await client.licensesForBible(111);
      expect(calls, 2);
    });

    test('no Cache-Control: every call requests (R3.2)', () async {
      final client = clientFor((_) => _ok([1]));

      await client.licensesForBible(111);
      await client.licensesForBible(111);

      expect(calls, 2);
    });

    test('another Bible is another entry', () async {
      final client = clientFor((_) => _ok([1], headers: {'cache-control': 'max-age=3600'}));

      await client.licensesForBible(111);
      await client.licensesForBible(206);

      expect(calls, 2);
    });

    test('concurrent identical calls share one request', () async {
      final client = YouVersionLicensesClient(
        appKey: 'k',
        httpClient: YouVersionHttpClient(
          client: MockClient((request) async {
            calls++;
            await Future<void>.delayed(const Duration(milliseconds: 5));
            return _ok([1]);
          }),
        ),
      );

      final results = await Future.wait([client.licensesForBible(111), client.licensesForBible(111)]);

      expect(calls, 1);
      expect(results.map((r) => r.single.id), [1, 1]);
    });
  });
}
