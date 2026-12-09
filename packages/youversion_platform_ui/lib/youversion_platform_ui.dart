/// Unofficial Flutter UI components for the YouVersion Platform.
///
/// No state-management dependency: every widget takes data/callbacks as
/// constructor parameters. Pair with `youversion_platform_core` for the
/// API clients that produce the data these widgets render.
library;

export 'src/l10n/youversion_ui_localizations.dart';
export 'src/l10n/youversion_ui_strings.dart';
export 'src/rendering/bible_text_node.dart' show extractVersePlainText, splitPassageHtmlByVerse;
export 'src/theme/bible_text_theme.dart';
export 'src/theme/reader_color_scheme.dart';
export 'src/theme/youversion_platform_theme.dart';
export 'src/widgets/bible_card.dart';
export 'src/widgets/bible_language_picker.dart';
export 'src/widgets/bible_text_view.dart';
export 'src/widgets/bible_version_picker.dart';
export 'src/widgets/sign_in/sign_in_error_dialog.dart';
export 'src/widgets/sign_in/sign_in_prompt_sheet.dart';
export 'src/widgets/sign_in/sign_out_confirmation_dialog.dart';
export 'src/widgets/sign_in/youversion_sign_in_button.dart';
export 'src/widgets/verse_action_sheet.dart';
export 'src/widgets/verse_image_view.dart';
export 'src/widgets/verse_of_the_day_card.dart';
