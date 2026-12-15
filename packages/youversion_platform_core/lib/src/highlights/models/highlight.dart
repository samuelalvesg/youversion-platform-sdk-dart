/// Highlight (text markup) of an authenticated user.
///
/// Contract validated against platform-sdk-kotlin, `highlights/models/Highlight.kt`.
class Highlight {
  Highlight({
    this.id,
    required this.bibleId,
    required this.passageId,
    required this.color,
    this.userId,
    this.createTime,
    this.updateTime,
  });

  factory Highlight.fromJson(Map<String, dynamic> json) {
    return Highlight(
      id: json['id'] as String?,
      bibleId: json['bible_id'] as int,
      passageId: json['passage_id'] as String,
      color: json['color'] as String,
      userId: json['user_id'] as String?,
      createTime: json['create_time'] as String?,
      updateTime: json['update_time'] as String?,
    );
  }

  // Nullable - confirmed against Kotlin's own model (`id: String? = null`)
  // and live: a real `listHighlights`/`createHighlight` response can omit
  // it. Previously required, which crashed `Highlight.fromJson` with an
  // uncaught type-cast error whenever it was missing - the exact root
  // cause of an "infinite loading" bug report (`BibleReader._loadChapter`
  // has no error handling around `listHighlights`, so the exception left
  // `isLoading` stuck `true` forever - see `docs/DECISIONS.md`).
  final String? id;
  final int bibleId;
  final String passageId;

  /// 6-character hex, lowercase, without `#` (e.g. `fffe00`). See
  /// [HighlightColors] for the official palette.
  final String color;
  final String? userId;
  final String? createTime;
  final String? updateTime;
}

/// Fixed highlight color palette - **not an API resource**, it's a
/// client-side constant identical across all official SDKs (confirmed
/// against platform-sdk-kotlin, `platform-reader/.../sheets/HighlightColor.kt`).
/// A supposedly remote `HighlightColor` endpoint does not exist.
abstract final class HighlightColors {
  static const String yellow = 'fffe00';
  static const String green = '5dff79';
  static const String cyan = '00d6ff';
  static const String orange = 'ffc66f';
  static const String pink = 'ff95ef';

  static const List<String> all = [yellow, green, cyan, orange, pink];

  /// Alternative palette, distinguishable under the 2 most common forms
  /// of color vision deficiency (deuteranopia/protanopia) - 5 hues from
  /// the Okabe & Ito (2008) "Color Universal Design" set, lightened
  /// (mixed toward white) to stay legible as a TEXT-HIGHLIGHT background.
  /// Same length/ordering as [all], so the two palettes map 1:1 by index.
  ///
  /// Rule: store the canonical hex ([all]) in the account and convert on
  /// display only. Use [canonicalColor] when the user picks a swatch and
  /// [displayColor] when painting a stored color.
  static const String colorblindYellow = 'f2e98a';
  static const String colorblindBluishGreen = '80cbb3';
  static const String colorblindSkyBlue = '8ecdf2';
  static const String colorblindOrange = 'e6b366';
  static const String colorblindReddishPurple = 'dda6c2';

  static const List<String> colorblindSafe = [
    colorblindYellow,
    colorblindBluishGreen,
    colorblindSkyBlue,
    colorblindOrange,
    colorblindReddishPurple,
  ];

  static final RegExp _hexPattern = RegExp(r'^[0-9a-f]{6}$');

  static String _normalize(String hex) {
    final value = (hex.startsWith('#') ? hex.substring(1) : hex).toLowerCase();
    if (!_hexPattern.hasMatch(value)) {
      throw ArgumentError.value(hex, 'hex', 'Expected a 6-digit hex color');
    }
    return value;
  }

  /// The color to paint for a stored [hex]: the colour-blind palette entry
  /// of the same index when [colorblind] is true, the standard one when
  /// false. A hex outside both palettes is returned normalized, unchanged.
  ///
  /// Throws [ArgumentError] if [hex] is not a 6-digit hex (optional `#`).
  static String displayColor(String hex, {required bool colorblind}) {
    final value = _normalize(hex);
    final index = _indexOf(value);
    if (index < 0) return value;
    return colorblind ? colorblindSafe[index] : all[index];
  }

  /// The standard-palette hex to store for [hex], whichever palette it came
  /// from. A hex outside both palettes is returned normalized, unchanged.
  ///
  /// Throws [ArgumentError] if [hex] is not a 6-digit hex (optional `#`).
  static String canonicalColor(String hex) {
    final value = _normalize(hex);
    final index = _indexOf(value);
    return index < 0 ? value : all[index];
  }

  static int _indexOf(String normalized) {
    final index = all.indexOf(normalized);
    return index >= 0 ? index : colorblindSafe.indexOf(normalized);
  }
}
