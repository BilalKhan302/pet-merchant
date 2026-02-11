import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/en_us.dart';
import '../../l10n/zh_cn.dart';

enum Language { en, zh }

class LanguageNotifier extends Notifier<Language> {
  @override
  Language build() => Language.en;

  void toggleLanguage() {
    state = state == Language.en ? Language.zh : Language.en;
  }

  void setLanguage(Language lang) {
    state = lang;
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, Language>(() {
  return LanguageNotifier();
});

final translationProvider = Provider<Map<String, String>>((ref) {
  final language = ref.watch(languageProvider);
  switch (language) {
    case Language.en:
      return EnUs.translations;
    case Language.zh:
      return ZhCn.translations;
  }
});

// Extension to make it easier to use in build methods
extension AppTranslations on WidgetRef {
  String tr(String key, {Map<String, String>? args}) {
    final translations = watch(translationProvider);
    String value = translations[key] ?? key;
    if (args != null) {
      args.forEach((k, v) {
        value = value.replaceAll('{$k}', v);
      });
    }
    return value;
  }
}
