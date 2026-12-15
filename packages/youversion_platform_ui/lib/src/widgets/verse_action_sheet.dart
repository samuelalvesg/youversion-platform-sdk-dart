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
  return switch (_canonicalOr(hex, hex)) {
    HighlightColors.yellow => strings.highlightColorYellow,
    HighlightColors.green => strings.highlightColorGreen,
    HighlightColors.cyan => strings.highlightColorCyan,
    HighlightColors.orange => strings.highlightColorOrange,
    HighlightColors.pink => strings.highlightColorPink,
    _ => hex,
  };
}

String? _canonicalOr(String hex, String? fallback) {
  try {
    return HighlightColors.canonicalColor(hex);
  } on ArgumentError {
    return fallback;
  }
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

  /// Which swatches to offer - defaults to [HighlightColors.all]. Drawn
  /// exactly as given unless [colorblindPalette] is true, in which case each
  /// palette entry is drawn as its colour-blind-safe counterpart. Whatever
  /// the list, [onColorSelected] reports the canonical (standard-palette,
  /// lowercase) hex, so the account stores one value per colour; a custom hex
  /// outside both palettes is reported lowercased and unchanged.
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

  static String? _canonicalOrNull(String? hex) => hex == null ? null : _canonicalOr(hex, null);

  // Only converts when the host opted in; otherwise [colors] is drawn as given.
  String _swatchHex(String hex) {
    if (!widget.colorblindPalette) return hex;
    try {
      return HighlightColors.displayColor(hex, colorblind: true);
    } on ArgumentError {
      return hex;
    }
  }

  void _selectColor(String hex) {
    final canonical = _canonicalOr(hex, hex)!;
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
                      hex: _swatchHex(hex),
                      label: _highlightColorLabel(strings, hex),
                      selected: _canonicalOr(hex, null) == _selectedColor,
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
    final color = Color(int.tryParse('FF$hex', radix: 16) ?? 0xFF9E9E9E);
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
