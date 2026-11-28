import 'package:english_professor/services/translation_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

void main() {
  final service = GoogleMlKitTranslationService();

  test('offers the selected common languages', () {
    expect(
      supportedTranslationLanguages.map((option) => option.name),
      [
        'English',
        'Urdu',
        'Hindi',
        'Arabic',
        'Spanish',
        'French',
        'Chinese',
      ],
    );
  });

  test('rejects empty input before invoking the platform translator', () {
    expect(
      () => service.translate(
        text: ' ',
        sourceLanguage: TranslateLanguage.english,
        targetLanguage: TranslateLanguage.urdu,
      ),
      throwsFormatException,
    );
  });

  test('rejects identical source and target languages', () {
    expect(
      () => service.translate(
        text: 'Hello',
        sourceLanguage: TranslateLanguage.english,
        targetLanguage: TranslateLanguage.english,
      ),
      throwsFormatException,
    );
  });

  test('enforces the on-device translation input limit', () {
    expect(
      () => service.translate(
        text: 'a' * (GoogleMlKitTranslationService.maxInputCharacters + 1),
        sourceLanguage: TranslateLanguage.english,
        targetLanguage: TranslateLanguage.urdu,
      ),
      throwsFormatException,
    );
  });
}
