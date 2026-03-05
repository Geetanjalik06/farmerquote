import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppLanguage { english, telugu }

class LanguageNotifier extends StateNotifier<AppLanguage> {
  LanguageNotifier() : super(AppLanguage.english);

  void toggle() {
    state =
        state == AppLanguage.english ? AppLanguage.telugu : AppLanguage.english;
  }
}

final languageProvider = StateNotifierProvider<LanguageNotifier, AppLanguage>(
  (ref) => LanguageNotifier(),
);
