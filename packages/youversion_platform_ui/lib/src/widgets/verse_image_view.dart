import 'package:material_ui/material_ui.dart';
import 'package:youversion_platform_core/youversion_platform_core.dart';

/// Verse art from `YouVersionImagesClient`: reserves its space from the
/// record's aspect ratio before any byte arrives, loads the [size] rendition,
/// and shows the credit line under the art when there is one.
///
/// Takes data in and builds nothing else: it never calls the API. When the
/// image fails to load it shows [errorBuilder]'s widget, or nothing.
class VerseImageView extends StatefulWidget {
  const VerseImageView({
    super.key,
    required this.image,
    this.size = VerseImageSize.card,
    this.semanticLabel,
    this.showAttribution = true,
    this.errorBuilder,
    this.brandingOverlay = false,
  });

  final VerseImage image;
  final VerseImageSize size;

  /// Accessible description, e.g. the localized reference. `null` hides the
  /// art from assistive technology (the verse text is already on screen).
  final String? semanticLabel;

  /// Shows [VerseImage.attribution] under the art when it is not empty.
  final bool showAttribution;

  /// Shown instead of the art and credit when the image cannot be loaded.
  final WidgetBuilder? errorBuilder;

  /// Draws the optional Bible App overlay in the lower third (not on
  /// [VerseImageSize.thumb]). Off by default: the API guide does not require it.
  final bool brandingOverlay;

  @override
  State<VerseImageView> createState() => _VerseImageViewState();
}

class _VerseImageViewState extends State<VerseImageView> {
  bool _failed = false;

  @override
  void didUpdateWidget(VerseImageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image.imageUrl != widget.image.imageUrl || oldWidget.size != widget.size) {
      _failed = false;
    }
  }

  void _markFailed() {
    if (_failed) return;
    // The image reports the failure while building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _failed = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return widget.errorBuilder?.call(context) ?? const SizedBox.shrink();

    final image = widget.image;
    final ratio = image.aspectRatio > 0 ? image.aspectRatio : image.width / image.height;
    final art = AspectRatio(
      aspectRatio: ratio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest),
          Image.network(
            image.sizedUrl(widget.size).toString(),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              _markFailed();
              return const SizedBox.shrink();
            },
          ),
          if (widget.brandingOverlay && widget.size != VerseImageSize.thumb)
            ExcludeSemantics(
              child: Align(
                alignment: const Alignment(0, 0.7),
                child: FractionallySizedBox(
                  widthFactor: 1 / 3,
                  child: Image.network(
                    VerseImageBranding.overlayUrl,
                    errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    final label = widget.semanticLabel;
    final described = label == null
        ? ExcludeSemantics(child: art)
        : Semantics(image: true, label: label, excludeSemantics: true, child: art);

    final attribution = image.attribution;
    if (!widget.showAttribution || attribution.isEmpty) return described;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        described,
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(attribution, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
