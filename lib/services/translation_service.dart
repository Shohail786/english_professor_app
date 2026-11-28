import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class TranslationLanguageOption {
  final TranslateLanguage language;
  final String name;

  const TranslationLanguageOption(this.language, this.name);
}

const List<TranslationLanguageOption> supportedTranslationLanguages = [
  TranslationLanguageOption(TranslateLanguage.english, 'English'),
  TranslationLanguageOption(TranslateLanguage.urdu, 'Urdu'),
  TranslationLanguageOption(TranslateLanguage.hindi, 'Hindi'),
  TranslationLanguageOption(TranslateLanguage.arabic, 'Arabic'),
  TranslationLanguageOption(TranslateLanguage.spanish, 'Spanish'),
  TranslationLanguageOption(TranslateLanguage.french, 'French'),
  TranslationLanguageOption(TranslateLanguage.chinese, 'Chinese'),
];

class GoogleMlKitTranslationService {
  static const int maxInputCharacters = 5000;

  Future<String> translate({
    required String text,
    required TranslateLanguage sourceLanguage,
    required TranslateLanguage targetLanguage,
  }) async {
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) {
      throw const FormatException('Enter text to translate.');
    }
    if (trimmedText.length > maxInputCharacters) {
      throw const FormatException(
        'Text must be 5,000 characters or fewer.',
      );
    }
    if (sourceLanguage == targetLanguage) {
      throw const FormatException('Choose two different languages.');
    }

    final translator = OnDeviceTranslator(
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
    );
    try {
      return await translator.translateText(trimmedText);
    } finally {
      await translator.close();
    }
  }
}
