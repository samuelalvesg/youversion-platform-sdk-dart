/// The `language_ranges[]` value that finds verse art for [languageTag].
///
/// `/v1/images` has art per base language only (regional tags such as `pt-BR`
/// or `es-MX` answer `204`), except Chinese: `zh-CN`, `zh-TW` and `zh-HK`.
/// `und` and an empty tag map to `en`.
String artLanguageRange(String languageTag) {
  final parts = languageTag.trim().toLowerCase().split(RegExp('[-_]')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty || parts.first == 'und') return 'en';
  final language = parts.first;
  if (language == 'yue') return 'zh-HK';
  if (language != 'zh') return language;

  final subtags = parts.skip(1);
  final script = subtags.where((p) => p.length == 4).firstOrNull;
  final region = subtags.where((p) => p.length == 2 || (p.length == 3 && int.tryParse(p) != null)).firstOrNull;
  final isHk = region == 'hk' || region == 'mo';
  if (script == 'hans') return 'zh-CN';
  if (script == 'hant') return isHk ? 'zh-HK' : 'zh-TW';
  if (isHk) return 'zh-HK';
  if (region == 'tw') return 'zh-TW';
  return 'zh-CN';
}
