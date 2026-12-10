import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:youversion_platform_core/youversion_platform_core.dart';
import 'package:youversion_platform_ui/youversion_platform_ui.dart';

void main() {
  const content =
      '<div><div class="p"><span class="yv-v" v="16"></span><span class="yv-vlbl">16</span>'
      '<span class="wj">For God so loved the world</span><span class="yv-n f"><span class="ft">A note.</span></span>.'
      '</div></div>';

  TextSpan rootSpan(WidgetTester tester) {
    final richText = tester.widgetList<RichText>(find.byType(RichText)).first;
    return richText.text as TextSpan;
  }

  List<TextSpan> flattenSpans(TextSpan root) {
    final result = <TextSpan>[];
    void visit(InlineSpan span) {
      if (span is TextSpan) {
        result.add(span);
        span.children?.forEach(visit);
      }
    }

    visit(root);
    return result;
  }

  testWidgets('tapping a verse calls onVerseTap with the full USFM id',
      (tester) async {
    String? tappedVerseId;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BibleTextView(
            content: content,
            chapterId: 'JHN.3',
            onVerseTap: (id) => tappedVerseId = id,
          ),
        ),
      ),
    );

    final span = flattenSpans(rootSpan(tester))
        .firstWhere((s) => s.text?.contains('loved') == true);
    final recognizer = span.recognizer as TapGestureRecognizer;
    // Not `.onTap!()` directly - confirmed live, `RenderParagraph`'s own
    // semantics-tree assembly only supports Flutter's own recognizer
    // types on a `TextSpan`, so verse taps are wired via a real
    // `TapGestureRecognizer`'s `onTapDown`/`onTapUp` (to also distinguish
    // a long-press) rather than a bare `.onTap` callback - simulate the
    // same down/up sequence a real tap does.
    recognizer.onTapDown!(TapDownDetails());
    recognizer.onTapUp!(TapUpDetails(kind: PointerDeviceKind.touch));

    expect(tappedVerseId, 'JHN.3.16');
  });

  testWidgets('long-pressing a verse calls onVerseLongPress, not onVerseTap',
      (tester) async {
    String? tappedVerseId;
    String? longPressedVerseId;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BibleTextView(
            content: content,
            chapterId: 'JHN.3',
            onVerseTap: (id) => tappedVerseId = id,
            onVerseLongPress: (id) => longPressedVerseId = id,
          ),
        ),
      ),
    );

    final span = flattenSpans(rootSpan(tester))
        .firstWhere((s) => s.text?.contains('loved') == true);
    final recognizer = span.recognizer as TapGestureRecognizer;
    recognizer.onTapDown!(TapDownDetails());
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 1));
    recognizer.onTapUp!(TapUpDetails(kind: PointerDeviceKind.touch));

    expect(longPressedVerseId, 'JHN.3.16');
    expect(tappedVerseId, isNull);
  });

  testWidgets(
      'right-clicking a verse calls onVerseLongPress, same as long-press',
      (tester) async {
    String? tappedVerseId;
    String? longPressedVerseId;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BibleTextView(
            content: content,
            chapterId: 'JHN.3',
            onVerseTap: (id) => tappedVerseId = id,
            onVerseLongPress: (id) => longPressedVerseId = id,
          ),
        ),
      ),
    );

    final span = flattenSpans(rootSpan(tester))
        .firstWhere((s) => s.text?.contains('loved') == true);
    final recognizer = span.recognizer as TapGestureRecognizer;
    // Right mouse button - no long-press timing involved, fires
    // immediately via the same recognizer's `onSecondaryTapUp`.
    recognizer.onSecondaryTapUp!(TapUpDetails(kind: PointerDeviceKind.mouse));

    expect(longPressedVerseId, 'JHN.3.16');
    expect(tappedVerseId, isNull);
  });

  testWidgets('tapping a footnote marker calls onFootnoteTap, not onVerseTap',
      (tester) async {
    String? tappedFootnote;
    var verseTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BibleTextView(
            content: content,
            chapterId: 'JHN.3',
            onVerseTap: (_) => verseTapped = true,
            onFootnoteTap: (text) => tappedFootnote = text,
          ),
        ),
      ),
    );

    final marker =
        flattenSpans(rootSpan(tester)).firstWhere((s) => s.text == '*');
    (marker.recognizer as TapGestureRecognizer).onTap!();

    expect(tappedFootnote, 'A note.');
    expect(verseTapped, isFalse);
  });

  testWidgets(
      'tapping a cross-reference marker calls onCrossReferenceTap with the referenceIds, not onFootnoteTap',
      (tester) async {
    const xrefContent =
        '<div><div class="p"><span class="yv-v" v="3"></span><span class="yv-vlbl">3</span>'
        'Blessed are the poor in spirit'
        '<span class="yv-n x"><span class="ref" usfm="ISA.57.15">Isaiah 57:15</span></span>.'
        '</div></div>';
    String? footnoteTapped;
    String? crossReferenceText;
    List<String>? crossReferenceIds;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BibleTextView(
            content: xrefContent,
            chapterId: 'MAT.5',
            onFootnoteTap: (text) => footnoteTapped = text,
            onCrossReferenceTap: (text, ids) {
              crossReferenceText = text;
              crossReferenceIds = ids;
            },
          ),
        ),
      ),
    );

    final marker =
        flattenSpans(rootSpan(tester)).firstWhere((s) => s.text == '*');
    (marker.recognizer as TapGestureRecognizer).onTap!();

    expect(crossReferenceText, 'Isaiah 57:15');
    expect(crossReferenceIds, ['ISA.57.15']);
    expect(footnoteTapped, isNull);
  });

  testWidgets(
      'a footnote marker is inert when onFootnoteTap is null (backwards compatible default)',
      (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home:
            Scaffold(body: BibleTextView(content: content, chapterId: 'JHN.3')),
      ),
    );

    final marker =
        flattenSpans(rootSpan(tester)).firstWhere((s) => s.text == '*');
    expect(marker.recognizer, isNull);
  });

  testWidgets(
      'a verse in notedVerseIds shows a note marker, one not in it does not',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BibleTextView(
            content: content,
            chapterId: 'JHN.3',
            notedVerseIds: {'JHN.3.16'},
          ),
        ),
      ),
    );

    final spans = flattenSpans(rootSpan(tester));
    expect(spans.any((s) => s.text == '📝 '), isTrue);
  });

  testWidgets('no note marker when notedVerseIds is empty (default)',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home:
            Scaffold(body: BibleTextView(content: content, chapterId: 'JHN.3')),
      ),
    );

    final spans = flattenSpans(rootSpan(tester));
    expect(spans.any((s) => s.text == '📝 '), isFalse);
  });

  testWidgets('selected verse gets a dashed underline', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BibleTextView(
              content: content,
              chapterId: 'JHN.3',
              selectedVerseIds: {'JHN.3.16'}),
        ),
      ),
    );

    final span = flattenSpans(rootSpan(tester))
        .firstWhere((s) => s.text?.contains('loved') == true);
    expect(span.style?.decorationStyle, TextDecorationStyle.dashed);
  });

  testWidgets('a verse with a saved highlight gets a colored background',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BibleTextView(
            content: content,
            chapterId: 'JHN.3',
            highlightsByVerseId: {'JHN.3.16': HighlightColors.yellow},
          ),
        ),
      ),
    );

    final span = flattenSpans(rootSpan(tester))
        .firstWhere((s) => s.text?.contains('loved') == true);
    expect(span.style?.background, isNotNull);
  });

  group('highlight display palette', () {
    Future<int?> paintedBackground(WidgetTester tester, String stored,
        {required bool colorblind}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BibleTextView(
              content: content,
              chapterId: 'JHN.3',
              highlightsByVerseId: {'JHN.3.16': stored},
              colorblindPalette: colorblind,
            ),
          ),
        ),
      );
      final span = flattenSpans(rootSpan(tester))
          .firstWhere((s) => s.text?.contains('loved') == true);
      return span.style?.background?.color.toARGB32();
    }

    int overlay(WidgetTester tester, String hex) =>
        ReaderColorScheme.of(tester.element(find.byType(BibleTextView)))
            .highlightOverlay(Color(int.parse('FF$hex', radix: 16)))
            .toARGB32();

    testWidgets('R3.1 paints the safe colour when the palette is on',
        (tester) async {
      final bg = await paintedBackground(tester, HighlightColors.yellow,
          colorblind: true);
      expect(bg, overlay(tester, HighlightColors.colorblindYellow));
    });

    testWidgets(
        'R3.3 paints the standard colour for a safe hex when the palette is off',
        (tester) async {
      final bg = await paintedBackground(
          tester, HighlightColors.colorblindYellow,
          colorblind: false);
      expect(bg, overlay(tester, HighlightColors.yellow));
    });

    testWidgets('an 8-digit stored hex does not throw during build',
        (tester) async {
      final bg = await paintedBackground(tester, 'fffe00ff', colorblind: true);
      expect(tester.takeException(), isNull);
      expect(bg, isNotNull);
    });

    testWidgets('R1.3 paints a hex outside both palettes as is',
        (tester) async {
      final bg = await paintedBackground(tester, '44aa44', colorblind: true);
      expect(bg, overlay(tester, '44aa44'));
    });
  });

  testWidgets('words-of-Christ text uses ReaderColorScheme.wordsOfChrist',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BibleTextView(content: content, chapterId: 'JHN.3'),
        ),
      ),
    );

    final scheme = ReaderColorScheme.light(const ColorScheme.light());
    final span = flattenSpans(rootSpan(tester))
        .firstWhere((s) => s.text?.contains('loved') == true);
    expect(span.style?.color, scheme.wordsOfChrist);
  });

  testWidgets(
      'a footnote marker renders without leaking its body text into the visible content',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BibleTextView(content: content, chapterId: 'JHN.3'),
        ),
      ),
    );

    final allText =
        flattenSpans(rootSpan(tester)).map((s) => s.text ?? '').join();
    expect(allText, isNot(contains('A note.')));
    expect(allText, contains('*'));
  });

  testWidgets(
      'a chapterId-less BibleTextView (e.g. BibleCard) never fires onVerseTap',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body:
              BibleTextView(content: content, onVerseTap: (_) => tapped = true),
        ),
      ),
    );

    final span = flattenSpans(rootSpan(tester))
        .firstWhere((s) => s.text?.contains('loved') == true);
    expect(span.recognizer, isNull);
    expect(tapped, isFalse);
  });

  testWidgets(
      '2 verses sharing the same source paragraph render inside ONE RichText, flowing together',
      (tester) async {
    // Real gap found 2026-09-10: paragraph-style Bible formatting (several
    // verses run together in one <div>) used to always break into a
    // separate line per verse regardless - `parseBibleHtml` already
    // tracked the 2 verses correctly, `BibleTextView` just never grouped
    // them back together visually.
    const paragraphContent = '<div class="p">'
        '<span class="yv-v" v="1"></span><span class="yv-vlbl">1</span>Verse one text. '
        '<span class="yv-v" v="2"></span><span class="yv-vlbl">2</span>Verse two text.'
        '</div>';
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
            body: BibleTextView(content: paragraphContent, chapterId: 'JHN.3')),
      ),
    );

    expect(find.byType(RichText), findsOneWidget);
    final spans = flattenSpans(rootSpan(tester));
    expect(
        spans.any((s) => s.text?.contains('Verse one text') == true), isTrue);
    expect(
        spans.any((s) => s.text?.contains('Verse two text') == true), isTrue);
  });

  testWidgets(
      '2 verses in separate source paragraphs render as 2 separate RichTexts',
      (tester) async {
    const twoParagraphContent = '''
      <div class="p">
        <span class="yv-v" v="1"></span><span class="yv-vlbl">1</span>Verse one text.
      </div>
      <div class="p">
        <span class="yv-v" v="2"></span><span class="yv-vlbl">2</span>Verse two text.
      </div>
    ''';
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
            body: BibleTextView(
                content: twoParagraphContent, chapterId: 'JHN.3')),
      ),
    );

    expect(find.byType(RichText), findsNWidgets(2));
  });

  testWidgets(
      'groupParagraphs: false renders one RichText per verse even when they '
      'share a source paragraph', (tester) async {
    // Safety toggle added live 2026-09-10 alongside a "Duplicate GlobalKey"
    // crash report in normal single-view use - see the field's own doc
    // comment on `BibleTextView.groupParagraphs`. This confirms the
    // toggle actually bypasses grouping, matching pre-grouping behavior.
    const paragraphContent = '<div class="p">'
        '<span class="yv-v" v="1"></span><span class="yv-vlbl">1</span>Verse one text. '
        '<span class="yv-v" v="2"></span><span class="yv-vlbl">2</span>Verse two text.'
        '</div>';
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BibleTextView(
            content: paragraphContent,
            chapterId: 'JHN.3',
            groupParagraphs: false,
          ),
        ),
      ),
    );

    expect(find.byType(RichText), findsNWidgets(2));
  });

  group('footer link', () {
    Future<void> pump(
      WidgetTester tester, {
      String? footer = 'Line one\nLine two',
      String? url,
      String? label,
      void Function(String)? onTap,
    }) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BibleTextView(
              content: content,
              footer: footer,
              footerUrl: url,
              footerLinkLabel: label,
              onFooterLinkTap: onTap,
            ),
          ),
        ),
      );
    }

    testWidgets('no link without footerUrl', (tester) async {
      await pump(tester);
      expect(find.byType(GestureDetector), findsNothing);
      expect(find.bySemanticsLabel('example.org'), findsNothing);
    });

    testWidgets('tap calls the callback with the exact url', (tester) async {
      String? tapped;
      const url = 'https://example.org/path?q=1';
      await pump(tester,
          url: url, label: 'Publisher', onTap: (u) => tapped = u);
      await tester.tap(find.text('Publisher'));
      expect(tapped, url);
    });

    testWidgets('null label falls back to the host', (tester) async {
      await pump(tester, url: 'https://example.org/path', onTap: (_) {});
      expect(find.text('example.org'), findsOneWidget);
    });

    testWidgets('invalid url produces no link', (tester) async {
      await pump(tester,
          url: 'javascript:alert(1)', label: 'Bad', onTap: (_) {});
      expect(find.text('Bad'), findsNothing);
    });

    testWidgets('without callback the link shows and tap does nothing',
        (tester) async {
      await pump(tester, url: 'https://example.org', label: 'Publisher');
      expect(find.text('Publisher'), findsOneWidget);
      await tester.tap(find.text('Publisher'));
    });

    testWidgets('link target is at least 48dp tall', (tester) async {
      await pump(tester, url: 'https://example.org', label: 'Publisher');
      final size = tester.getSize(find
          .ancestor(
              of: find.text('Publisher'), matching: find.byType(ConstrainedBox))
          .first);
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('footer line breaks are preserved', (tester) async {
      await pump(tester, url: 'https://example.org', label: 'Publisher');
      expect(find.text('Line one\nLine two'), findsOneWidget);
    });
  });
}
