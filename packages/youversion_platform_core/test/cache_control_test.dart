import 'package:test/test.dart';
import 'package:youversion_platform_core/youversion_platform_core.dart';

void main() {
  group('YouVersionCacheControl.parse', () {
    test('public without max-age', () {
      final cc = YouVersionCacheControl.parse('public');
      expect(cc.isPublic, isTrue);
      expect(cc.maxAge, isNull);
    });

    test('private with max-age', () {
      final cc = YouVersionCacheControl.parse('private, max-age=60');
      expect(cc.isPrivate, isTrue);
      expect(cc.maxAge, 60);
    });

    test('quoted max-age', () {
      expect(YouVersionCacheControl.parse('max-age="120"').maxAge, 120);
    });

    test('non-numeric max-age is null', () {
      expect(YouVersionCacheControl.parse('max-age=abc').maxAge, isNull);
    });

    test('directive names are case-insensitive; unknown ones are ignored', () {
      final cc = YouVersionCacheControl.parse('No-Store, MAX-AGE=5, immutable');
      expect(cc.noStore, isTrue);
      expect(cc.maxAge, 5);
    });

    test('null header is the empty policy', () {
      final cc = YouVersionCacheControl.parse(null);
      expect(cc.maxAge, isNull);
      expect(cc.lifetime(), isNull);
    });
  });

  group('lifetime', () {
    test('max-age minus Age (R1.2)', () {
      expect(YouVersionCacheControl.parse('max-age=100').lifetime(age: '40'), const Duration(seconds: 60));
    });

    test('clamped at zero', () {
      expect(YouVersionCacheControl.parse('max-age=100').lifetime(age: '500'), Duration.zero);
    });

    test('no max-age -> null (R1.1)', () {
      expect(YouVersionCacheControl.parse('public').lifetime(), isNull);
    });

    test('no-store and no-cache -> null', () {
      expect(YouVersionCacheControl.parse('no-store, max-age=60').lifetime(), isNull);
      expect(YouVersionCacheControl.parse('no-cache, max-age=60').lifetime(), isNull);
    });

    test('unparseable Age counts as zero', () {
      expect(YouVersionCacheControl.parse('max-age=10').lifetime(age: 'x'), const Duration(seconds: 10));
    });
  });
}
