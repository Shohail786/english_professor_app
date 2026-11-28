import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../services/translation_service.dart';

class TranslatorScreen extends StatefulWidget {
  const TranslatorScreen({super.key});

  @override
  State<TranslatorScreen> createState() => _TranslatorScreenState();
}

class _TranslatorScreenState extends State<TranslatorScreen> {
  final GoogleMlKitTranslationService _translationService =
      GoogleMlKitTranslationService();
  final TextEditingController _inputController = TextEditingController();

  TranslateLanguage _sourceLanguage = TranslateLanguage.english;
  TranslateLanguage _targetLanguage = TranslateLanguage.urdu;
  String _translation = '';
  bool _translating = false;

  Future<void> _translate() async {
    setState(() {
      _translating = true;
      _translation = '';
    });

    try {
      final result = await _translationService.translate(
        text: _inputController.text,
        sourceLanguage: _sourceLanguage,
        targetLanguage: _targetLanguage,
      );

      if (!mounted) return;
      setState(() {
        _translation = result;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Translation failed: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _translating = false;
        });
      }
    }
  }

  void _swapLanguages() {
    final previousTranslation = _translation;
    final previousInput = _inputController.text;

    setState(() {
      final previousSource = _sourceLanguage;
      _sourceLanguage = _targetLanguage;
      _targetLanguage = previousSource;

      if (previousTranslation.isNotEmpty) {
        _inputController.text = previousTranslation;
        _translation = previousInput;
      }
    });
  }

  Widget _languageDropdown({
    required String label,
    required TranslateLanguage value,
    required ValueChanged<TranslateLanguage?> onChanged,
  }) {
    return Expanded(
      child: DropdownButtonFormField<TranslateLanguage>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        items: [
          for (final option in supportedTranslationLanguages)
            DropdownMenuItem(
              value: option.language,
              child: Text(
                option.name,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: _translating ? null : onChanged,
      ),
    );
  }

  bool _isRightToLeft(TranslateLanguage language) {
    return language == TranslateLanguage.arabic ||
        language == TranslateLanguage.urdu;
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sameLanguage = _sourceLanguage == _targetLanguage;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Translator'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Google ML Kit translates on this device. The first '
                        'translation may download language models; afterward '
                        'those languages can work offline.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _languageDropdown(
                  label: 'From',
                  value: _sourceLanguage,
                  onChanged: (language) {
                    if (language == null) return;
                    setState(() {
                      _sourceLanguage = language;
                      _translation = '';
                    });
                  },
                ),
                IconButton(
                  tooltip: 'Swap languages',
                  onPressed: _translating ? null : _swapLanguages,
                  icon: const Icon(Icons.swap_horiz),
                ),
                _languageDropdown(
                  label: 'To',
                  value: _targetLanguage,
                  onChanged: (language) {
                    if (language == null) return;
                    setState(() {
                      _targetLanguage = language;
                      _translation = '';
                    });
                  },
                ),
              ],
            ),
            if (sameLanguage)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Choose two different languages.',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _inputController,
              enabled: !_translating,
              minLines: 5,
              maxLines: 8,
              maxLength: GoogleMlKitTranslationService.maxInputCharacters,
              textDirection: _isRightToLeft(_sourceLanguage)
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'Text to translate',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {
                _translation = '';
              }),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _translating ||
                      sameLanguage ||
                      _inputController.text.trim().isEmpty
                  ? null
                  : _translate,
              icon: _translating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.translate),
              label: Text(_translating ? 'Translating...' : 'Translate'),
            ),
            if (_translation.isNotEmpty) ...[
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Translation',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Copy translation',
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: _translation),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Translation copied'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy_outlined),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        _translation,
                        textDirection: _isRightToLeft(_targetLanguage)
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        style: const TextStyle(fontSize: 17, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
