import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:youversion_platform_core/youversion_platform_core.dart';

void main() {
  group('YouVersionHttpClient', () {
    test('429 always maps to rateLimited, regardless of the caller\'s reasonForStatus', () async {
      final mockClient = MockClient((request) async => http.Response('too many requests', 429));
      final client = YouVersionHttpClient(client: mockClient);

      try {
        // A reasonForStatus that would otherwise map every non-2xx status
        // to something else - 429 must still win.
        await client.getJson(
          Uri.parse('https://api.youversion.com/v1/bibles'),
          reasonForStatus: (_) => YouVersionErrorReason.cannotDownload,
        );
        fail('expected a YouVersionException');
      } on YouVersionException catch (e) {
        expect(e.reason, YouVersionErrorReason.rateLimited);
        expect(e.statusCode, 429);
      }
    });

    test('429 parses Retry-After (seconds) into retryAfter - confirmed live, "retry-after: 600"', () async {
      final mockClient = MockClient(
        (request) async => http.Response('too many requests', 429, headers: {'retry-after': '600'}),
      );
      final client = YouVersionHttpClient(client: mockClient);

      try {
        await client.getJson(Uri.parse('https://api.youversion.com/v1/bibles'));
        fail('expected a YouVersionException');
      } on YouVersionException catch (e) {
        expect(e.retryAfter, const Duration(seconds: 600));
      }
    });

    test('429 without a Retry-After header leaves retryAfter null', () async {
      final mockClient = MockClient((request) async => http.Response('too many requests', 429));
      final client = YouVersionHttpClient(client: mockClient);

      try {
        await client.getJson(Uri.parse('https://api.youversion.com/v1/bibles'));
        fail('expected a YouVersionException');
      } on YouVersionException catch (e) {
        expect(e.retryAfter, isNull);
      }
    });

    test('a non-429 status still uses the caller-supplied reasonForStatus', () async {
      final mockClient = MockClient((request) async => http.Response('forbidden', 403));
      final client = YouVersionHttpClient(client: mockClient);

      try {
        await client.getJson(
          Uri.parse('https://api.youversion.com/v1/bibles'),
          reasonForStatus: (status) =>
              status == 403 ? YouVersionErrorReason.notPermitted : YouVersionErrorReason.cannotDownload,
        );
        fail('expected a YouVersionException');
      } on YouVersionException catch (e) {
        expect(e.reason, YouVersionErrorReason.notPermitted);
      }
    });

    group('getJsonResponse', () {
      test('returns status, lower-case headers and the decoded body (R3.1)', () async {
        final client = YouVersionHttpClient(
          client: MockClient(
            (request) async => http.Response(
              '{"a":1}',
              200,
              headers: {'Cache-Control': 'max-age=60', 'Age': '10', 'Vary': 'Accept-Language, X-Other'},
            ),
          ),
        );

        final response = await client.getJsonResponse(Uri.parse('https://api.youversion.com/v1/x'));

        expect(response.statusCode, 200);
        expect(response.body, {'a': 1});
        expect(response.headers['cache-control'], 'max-age=60');
        expect(response.age, '10');
        expect(response.cacheControl.maxAge, 60);
        expect(response.vary, ['accept-language', 'x-other']);
      });

      test('an empty 204 body is an empty map', () async {
        final client = YouVersionHttpClient(client: MockClient((request) async => http.Response('', 204)));

        final response = await client.getJsonResponse(Uri.parse('https://api.youversion.com/v1/x'));

        expect(response.statusCode, 204);
        expect(response.body, isEmpty);
        expect(response.vary, isEmpty);
      });

      test('getJson still returns only the body', () async {
        final client = YouVersionHttpClient(client: MockClient((request) async => http.Response('{"a":1}', 200)));

        expect(await client.getJson(Uri.parse('https://api.youversion.com/v1/x')), {'a': 1});
      });

      test('429 keeps rateLimited with retryAfter', () async {
        final client = YouVersionHttpClient(
          client: MockClient((request) async => http.Response('', 429, headers: {'retry-after': '600'})),
        );

        await expectLater(
          client.getJsonResponse(Uri.parse('https://api.youversion.com/v1/x')),
          throwsA(
            isA<YouVersionException>()
                .having((e) => e.reason, 'reason', YouVersionErrorReason.rateLimited)
                .having((e) => e.retryAfter, 'retryAfter', const Duration(seconds: 600)),
          ),
        );
      });
    });
  });
}
