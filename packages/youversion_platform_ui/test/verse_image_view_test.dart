import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:youversion_platform_core/youversion_platform_core.dart';
import 'package:youversion_platform_ui/youversion_platform_ui.dart';

VerseImage _image({String attribution = 'Photo by Someone', double ratio = 0.562}) => VerseImage(
      id: 'i1',
      imageUrl: 'https://cdn.example.com/a/i1.jpg',
      passageId: 'JHN.3.16',
      attribution: attribution,
      languageTag: 'en',
      width: 562,
      height: 1000,
      aspectRatio: ratio,
    );

Widget _host(Widget child, {double width = 300}) => MaterialApp(
      home: Scaffold(body: Center(child: SizedBox(width: width, child: child))),
    );

void main() {
  testWidgets('a failing network image shows the caller errorBuilder without an exception (R4.1)', (tester) async {
    await tester.pumpWidget(_host(VerseImageView(image: _image(), errorBuilder: (_) => const Text('fallback'))));
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('fallback'), findsOneWidget);
    expect(find.text('Photo by Someone'), findsNothing);
  });

  testWidgets('without an errorBuilder a failure collapses to nothing (R4.1)', (tester) async {
    await tester.pumpWidget(_host(VerseImageView(image: _image())));
    await tester.pump();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(AspectRatio), findsNothing);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('an empty attribution builds no Text (R4.2)', (tester) async {
    await tester.pumpWidget(_host(VerseImageView(image: _image(attribution: ''))));

    expect(find.byType(Text), findsNothing);
  });

  testWidgets('attribution shows under the art, and showAttribution false hides it', (tester) async {
    await tester.pumpWidget(_host(VerseImageView(image: _image())));
    expect(find.text('Photo by Someone'), findsOneWidget);

    await tester.pumpWidget(_host(VerseImageView(image: _image(), showAttribution: false)));
    expect(find.text('Photo by Someone'), findsNothing);
  });

  testWidgets('semanticLabel labels the image node (R4.3)', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(VerseImageView(image: _image(), semanticLabel: 'João 3:16')));

    expect(find.bySemanticsLabel('João 3:16'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a null semanticLabel excludes the art from semantics (R4.3)', (tester) async {
    await tester.pumpWidget(_host(VerseImageView(image: _image(attribution: ''))));

    expect(
      find.descendant(
        of: find.byType(VerseImageView),
        matching: find.byWidgetPredicate((w) => w is ExcludeSemantics && w.excluding),
      ),
      findsWidgets,
    );
  });

  testWidgets('reserves width / aspectRatio of height before any byte loads (R4.4)', (tester) async {
    await tester.pumpWidget(_host(VerseImageView(image: _image(attribution: ''))));

    final box = tester.getSize(find.byType(AspectRatio));
    expect(box.width, 300);
    expect(box.height, closeTo(300 / 0.562, 1));
  });

  testWidgets('requests the sized rendition', (tester) async {
    await tester.pumpWidget(_host(VerseImageView(image: _image(attribution: ''), size: VerseImageSize.thumb)));

    final network = tester.widget<Image>(find.byType(Image).first);
    expect((network.image as NetworkImage).url, 'https://cdn.example.com/a/i1.jpg?size=thumb');
  });

  testWidgets('the overlay is off by default, drawn on request, and never on thumb (R4.5)', (tester) async {
    bool hasOverlay() => tester
        .widgetList<Image>(find.byType(Image))
        .any((i) => i.image is NetworkImage && (i.image as NetworkImage).url == VerseImageBranding.overlayUrl);

    await tester.pumpWidget(_host(VerseImageView(image: _image(attribution: ''))));
    expect(hasOverlay(), isFalse);

    await tester.pumpWidget(_host(VerseImageView(image: _image(attribution: ''), brandingOverlay: true)));
    expect(hasOverlay(), isTrue);

    await tester.pumpWidget(
      _host(VerseImageView(image: _image(attribution: ''), brandingOverlay: true, size: VerseImageSize.thumb)),
    );
    expect(hasOverlay(), isFalse);
  });
}
