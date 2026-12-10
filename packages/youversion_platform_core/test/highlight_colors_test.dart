import 'package:test/test.dart';
import 'package:youversion_platform_core/youversion_platform_core.dart';

void main() {
  group('displayColor', () {
    for (var i = 0; i < HighlightColors.all.length; i++) {
      final standard = HighlightColors.all[i];
      final safe = HighlightColors.colorblindSafe[i];

      test('R1.1 standard #$i maps to the safe colour of the same index', () {
        expect(HighlightColors.displayColor(standard, colorblind: true), safe);
        expect(HighlightColors.displayColor(standard, colorblind: false), standard);
      });

      test('R1.2 safe #$i is shown as standard when the palette is off', () {
        expect(HighlightColors.displayColor(safe, colorblind: false), standard);
        expect(HighlightColors.displayColor(safe, colorblind: true), safe);
      });
    }

    test('R1.3 a hex outside both palettes is returned normalized', () {
      expect(HighlightColors.displayColor('44AA44', colorblind: true), '44aa44');
      expect(HighlightColors.displayColor('#44aa44', colorblind: false), '44aa44');
    });

    test('accepts upper case and a leading #', () {
      expect(HighlightColors.displayColor('#FFFE00', colorblind: true), 'f2e98a');
    });

    test('R1.6 rejects a non 6-digit hex', () {
      for (final bad in ['', 'fff', 'fffe0', 'fffe000', 'gggggg', '##fffe00']) {
        expect(() => HighlightColors.displayColor(bad, colorblind: true), throwsArgumentError, reason: bad);
      }
    });
  });

  group('canonicalColor', () {
    test('R1.4 maps a safe hex to the standard one', () {
      expect(HighlightColors.canonicalColor('80CBB3'), '5dff79');
      expect(HighlightColors.canonicalColor('#FFFE00'), 'fffe00');
    });

    test('R1.4 leaves a hex outside both palettes unchanged', () {
      expect(HighlightColors.canonicalColor('44AA44'), '44aa44');
    });

    test('R1.6 rejects a non 6-digit hex', () {
      expect(() => HighlightColors.canonicalColor('xyz'), throwsArgumentError);
    });
  });

  test('R1.5 round trip keeps the canonical colour', () {
    for (final hex in [...HighlightColors.all, ...HighlightColors.colorblindSafe]) {
      for (final colorblind in [true, false]) {
        expect(
          HighlightColors.canonicalColor(HighlightColors.displayColor(hex, colorblind: colorblind)),
          HighlightColors.canonicalColor(hex),
        );
      }
    }
  });
}
