import 'package:test/test.dart';
import 'package:youversion_platform_core/youversion_platform_core.dart';

Map<String, dynamic> _json({Object? agreedDt, Object? yvpUserId}) => {
      'id': 7,
      'name': 'Publisher licence',
      'version': 3,
      'organization_id': '5a2c0c0e-0000-4000-8000-000000000001',
      'html': '<p>Terms</p>',
      'bible_ids': [111],
      'content_types': {'bible': 66, 'audio': 2, 'future_type': 1},
      'uri': 'https://example.com/license/7',
      'agreed_dt': agreedDt,
      'yvp_user_id': yvpUserId,
    };

void main() {
  test('null agreed_dt and yvp_user_id parse (R1.1)', () {
    final license = YouVersionLicense.fromJson(_json());

    expect(license.agreedAt, isNull);
    expect(license.yvpUserId, isNull);
    expect(license.id, 7);
    expect(license.bibleIds, [111]);
    expect(license.organizationId, '5a2c0c0e-0000-4000-8000-000000000001');
  });

  test('agreed_dt is parsed as UTC', () {
    final license = YouVersionLicense.fromJson(_json(agreedDt: '2026-01-02T03:04:05-03:00', yvpUserId: 'u1'));

    expect(license.agreedAt, DateTime.utc(2026, 1, 2, 6, 4, 5));
    expect(license.agreedAt!.isUtc, isTrue);
    expect(license.yvpUserId, 'u1');
  });

  test('unknown content_types keys are kept', () {
    final license = YouVersionLicense.fromJson(_json());

    expect(license.contentTypes, {'bible': 66, 'audio': 2, 'future_type': 1});
  });
}
