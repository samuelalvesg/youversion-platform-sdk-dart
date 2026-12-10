import 'package:material_ui/material_ui.dart';
import 'package:youversion_platform_core/youversion_platform_core.dart';

import '../l10n/youversion_ui_localizations.dart';
import '../l10n/youversion_ui_strings.dart';

/// Screen-reader label for a highlight-color swatch. `HighlightColors` is a
/// fixed 5-color palette (not remote, see [HighlightColors] doc comment),
/// so this mapping is safe to hardcode rather than threading a name through
/// core's hex-only constants. Looked up by canonical hex so a colour-blind
/// swatch is named by its index, never read out as a raw hex.
String _highlightColorLabel(YouVersionUiLocalizations strings, String hex) {
  return switch (HighlightColors.canonicalColor(hex)) {
    HighlightColors.yellow => strings.highlightColorYellow,
    HighlightColors.green => strings.highlightColorGreen,
    HighlightColors.cyan => strings.highlightColorCyan,
    HighlightColors.orange => strings.highlightColorOrange,
    HighlightColors.pink => strings.highlightColorPink,
    _ => hex,
  };
}

/// Bottom sheet shown when a verse/passage is selected: copy, share, and
/// highlight-color swatches (from `HighlightColors`, `youversion_platform_core`
/// - the fixed 5-color palette, not fetched from an API).
///
/// Mirrors React's `components/verse-action-popover.tsx`, Kotlin's
/// `platform-reader/.../sheets/HighlightColor.kt` swatch row.
///
/// All actions are callbacks - this widget never touches
/// `YouVersionHighlightsClient` directly.
///
/// Keeps its own local copy of [selectedColor] - same reasoning as
/// `FontSettingsSheet`: `showModalBottomSheet`'s `builder` isn't
/// re-invoked just because the caller's state changes elsewhere, so
/// without local state the swatch selection ring wouldn't update on tap
/// even though [onColorSelected] does fire.
class VerseActionSheet extends StatefulWidget {
  const VerseActionSheet({
    super.key,
    this.onCopy,
    this.onShare,
    this.onColorSelected,
    this.onRemoveHighlight,
    this.selectedColor,
    this.colors = HighlightColors.all,
    this.colorblindPalette = false,
  });

  final VoidCallback? onCopy;
  final VoidCallback? onShare;
  final ValueChanged<String>? onColorSelected;
  final VoidCallback? onRemoveHighlight;

  /// Hex color (from [HighlightColors]) currently applied, if any - drawn
  /// with a selection ring.
  final String? selectedColor;

  /// Which palette to show as swatches - defaults to
  /// [HighlightColors.all], the same fixed 5-color set every official
  /// SDK uses. A host app can pass [HighlightColors.colorblindSafe]
  /// instead (or any other 5-hex list) as a user-facing accessibility
  /// preference - swapping this never touches highlights already
  /// created with a color from the OTHER palette, each highlight just
  /// stores its own hex regardless of which list offered it.
  final List<String> colors;

  /// Shows each swatch of [colors] as its colour-blind-safe counterpart.
  /// [onColorSelected] still receives the canonical (standard) hex, so the
  /// account stores the same value regardless of this preference.
  final bool colorblindPalette;

  @override
  State<VerseActionSheet> createState() => _VerseActionSheetState();
}

class _VerseActionSheetState extends State<VerseActionSheet> {
  late String? _selectedColor = _canonicalOrNull(widget.selectedColor);

  static String? _canonicalOrNull(String? hex) {
    if (hex == null) return null;
    try {
      return HighlightColors.canonicalColor(hex);
    } on ArgumentError {
      return null;
    }
  }

  void _selectColor(String hex) {
    final canonical = HighlightColors.canonicalColor(hex);
    setState(() => _selectedColor = canonical);
    widget.onColorSelected?.call(canonical);
  }

  void _removeHighlight() {
    setState(() => _selectedColor = null);
    widget.onRemoveHighlight?.call();
  }

  @override
  Widget build(BuildContext context) {
    final strings = youVersionUiStringsOf(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              container: true,
              label: strings.highlightColorsLabel,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final hex in widget.colors)
                    _ColorSwatch(
                      hex: HighlightColors.displayColor(hex, colorblind: widget.colorblindPalette),
                      label: _highlightColorLabel(strings, hex),
                      selected: HighlightColors.canonicalColor(hex) == _selectedColor,
                      onTap: () => _selectColor(hex),
                    ),
                  if (_selectedColor != null)
                    IconButton(
                      icon: const Icon(Icons.format_color_reset_outlined),
                      tooltip: strings.clearHighlightTooltip,
                      onPressed: widget.onRemoveHighlight == null ? null : _removeHighlight,
                    ),
                ],
              ),
            ),
            const Divider(height: 24),
            Row(
              children: [
                if (widget.onCopy != null)
                  Expanded(
                    child: TextButton.icon(
                      onPressed: widget.onCopy,
                      icon: const Icon(Icons.copy_outlined),
                      label: Text(strings.copyButton),
                    ),
                  ),
                if (widget.onShare != null)
                  Expanded(
                    child: TextButton.icon(
                      onPressed: widget.onShare,
                      icon: const Icon(Icons.share_outlined),
                      label: Text(strings.shareButton),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.hex, required this.label, required this.selected, required this.onTap});

  final String hex;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(int.parse('FF$hex', radix: 16));
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: selected ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2) : null,
          ),
        ),
      ),
    );
  }
}
