import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:youversion_platform_core/youversion_platform_core.dart';
import 'package:youversion_platform_ui/youversion_platform_ui.dart';

void main() {
  testWidgets('shows HighlightColors.all swatches by default', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: VerseActionSheet())),
    );

    expect(find.byType(GestureDetector), findsWidgets);
    // 5 color circles rendered as separate `Container`s inside `InkWell`s -
    // asserting the exact count (not just >0) catches an accidental
    // duplicate/missing swatch.
    expect(find.byWidgetPredicate(_isColorSwatch), findsNWidgets(5));
  });

  testWidgets('honors a custom colors list instead of HighlightColors.all', (tester) async {
    String? tapped;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VerseActionSheet(
            colors: HighlightColors.colorblindSafe,
            onColorSelected: (hex) => tapped = hex,
          ),
        ),
      ),
    );

    expect(find.byWidgetPredicate(_isColorSwatch), findsNWidgets(5));

    await tester.tap(find.byWidgetPredicate(_isColorSwatch).first);
    expect(tapped, HighlightColors.all.first);
  });

  group('host-passed colors', () {
    Future<List<Color?>> swatches(WidgetTester tester, {required bool colorblind}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerseActionSheet(
              colors: HighlightColors.colorblindSafe,
              colorblindPalette: colorblind,
            ),
          ),
        ),
      );
      return tester
          .widgetList<Container>(find.byWidgetPredicate(_isColorSwatch))
          .map((c) => (c.decoration as BoxDecoration).color)
          .toList();
    }

    Color rgb(String hex) => Color(int.parse('FF$hex', radix: 16));

    testWidgets('flag off draws a safe list exactly as given', (tester) async {
      expect(await swatches(tester, colorblind: false), HighlightColors.colorblindSafe.map(rgb).toList());
    });

    testWidgets('flag on keeps a safe list safe', (tester) async {
      expect(await swatches(tester, colorblind: true), HighlightColors.colorblindSafe.map(rgb).toList());
    });

    testWidgets('an 8-digit custom hex does not throw and is reported as given', (tester) async {
      String? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerseActionSheet(
              colors: const ['fffe00ff'],
              selectedColor: 'fffe00ff',
              colorblindPalette: true,
              onColorSelected: (hex) => tapped = hex,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byWidgetPredicate(_isColorSwatch));
      expect(tapped, 'fffe00ff');
    });
  });

  group('colorblindPalette', () {
    Future<void> pump(WidgetTester tester, {bool colorblind = true, String? selected, ValueChanged<String>? onColor}) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VerseActionSheet(
              colorblindPalette: colorblind,
              selectedColor: selected,
              onColorSelected: onColor,
            ),
          ),
        ),
      );
    }

    List<Color?> swatchColors(WidgetTester tester) => tester
        .widgetList<Container>(find.byWidgetPredicate(_isColorSwatch))
        .map((c) => (c.decoration as BoxDecoration).color)
        .toList();

    Color rgb(String hex) => Color(int.parse('FF$hex', radix: 16));

    testWidgets('R3.1 offers the 5 safe swatches', (tester) async {
      await pump(tester);
      expect(swatchColors(tester), HighlightColors.colorblindSafe.map(rgb).toList());
    });

    testWidgets('R2.1 tapping the safe green swatch reports the canonical hex', (tester) async {
      String? tapped;
      await pump(tester, onColor: (hex) => tapped = hex);
      await tester.tap(find.byWidgetPredicate(_isColorSwatch).at(1));
      expect(tapped, '5dff79');
    });

    testWidgets('R3.1 a verse stored as the standard hex shows the safe swatch as selected', (tester) async {
      await pump(tester, selected: HighlightColors.yellow);
      final selected = tester
          .widgetList<Container>(find.byWidgetPredicate(_isColorSwatch))
          .map((c) => (c.decoration as BoxDecoration).border != null)
          .toList();
      expect(selected, [true, false, false, false, false]);
    });

    testWidgets('R3.2 swatches are named by index in both palettes, never by hex', (tester) async {
      final handle = tester.ensureSemantics();
      for (final colorblind in [true, false]) {
        await pump(tester, colorblind: colorblind);
        for (final name in ['Yellow highlight', 'Green highlight', 'Cyan highlight', 'Orange highlight', 'Pink highlight']) {
          expect(find.bySemanticsLabel(name), findsOneWidget, reason: '$name colorblind=$colorblind');
        }
        for (final hex in [...HighlightColors.all, ...HighlightColors.colorblindSafe]) {
          expect(find.bySemanticsLabel(hex), findsNothing, reason: hex);
        }
      }
      handle.dispose();
    });
  });
}

bool _isColorSwatch(Widget w) =>
    w is Container && w.decoration is BoxDecoration && (w.decoration as BoxDecoration).shape == BoxShape.circle;
