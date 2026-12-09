import 'package:test/test.dart';
import 'package:youversion_platform_core/youversion_platform_core.dart';

void main() {
  test('regional tags map to the base language (R2.1)', () {
    expect(artLanguageRange('pt-BR'), 'pt');
    expect(artLanguageRange('es-MX'), 'es');
    expect(artLanguageRange('en_US'), 'en');
    expect(artLanguageRange('PT-br'), 'pt');
  });

  test('Chinese maps to zh-CN, zh-TW or zh-HK (R2.2)', () {
    expect(artLanguageRange('zh'), 'zh-CN');
    expect(artLanguageRange('zh-Hans'), 'zh-CN');
    expect(artLanguageRange('zh-SG'), 'zh-CN');
    expect(artLanguageRange('zh-CN'), 'zh-CN');
    expect(artLanguageRange('zh-Hant'), 'zh-TW');
    expect(artLanguageRange('zh-TW'), 'zh-TW');
    expect(artLanguageRange('ZH_tw'), 'zh-TW');
    expect(artLanguageRange('zh-HK'), 'zh-HK');
    expect(artLanguageRange('zh-MO'), 'zh-HK');
    expect(artLanguageRange('zh-Hant-HK'), 'zh-HK');
    expect(artLanguageRange('yue'), 'zh-HK');
  });

  test('und and empty map to en', () {
    expect(artLanguageRange('und'), 'en');
    expect(artLanguageRange(''), 'en');
    expect(artLanguageRange('  '), 'en');
  });
}
