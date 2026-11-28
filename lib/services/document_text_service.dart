import 'dart:convert';
import 'dart:io';

import 'package:doc_text_extractor/doc_text_extractor.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class ExtractedDocument {
  final String text;
  final bool wasTruncated;

  const ExtractedDocument({
    required this.text,
    required this.wasTruncated,
  });
}

class DocumentTextService {
  static const int maxFileBytes = 20 * 1024 * 1024;
  static const int maxCharacters = 1800;

  Future<ExtractedDocument> extract({
    required String path,
    required String fileName,
  }) async {
    final file = File(path);
    if (!await file.exists()) {
      throw FileSystemException(
          'The selected file is no longer available.', path);
    }

    if (await file.length() > maxFileBytes) {
      throw const FormatException('Choose a file smaller than 20 MiB.');
    }

    final extension = fileName.split('.').last.toLowerCase();
    final text = switch (extension) {
      'jpg' ||
      'jpeg' ||
      'png' ||
      'webp' ||
      'bmp' =>
        await _extractImageText(path),
      'txt' => utf8.decode(await file.readAsBytes(), allowMalformed: true),
      'md' ||
      'pdf' ||
      'doc' ||
      'docx' =>
        (await TextExtractor().extractText(path, isUrl: false)).text,
      _ =>
        throw FormatException('The .$extension file format is not supported.'),
    };

    final normalizedText = text.trim();
    if (normalizedText.isEmpty) {
      if (extension == 'pdf') {
        throw const FormatException(
          'No selectable text was found in this PDF. For a scanned page, '
          'attach a screenshot or image instead.',
        );
      }
      throw const FormatException(
        'No readable text was found in this file.',
      );
    }

    final codePoints = normalizedText.runes;
    final wasTruncated = codePoints.length > maxCharacters;
    final limitedText = wasTruncated
        ? String.fromCharCodes(codePoints.take(maxCharacters))
        : normalizedText;

    return ExtractedDocument(
      text: limitedText,
      wasTruncated: wasTruncated,
    );
  }

  Future<String> _extractImageText(String path) async {
    final recognizer = TextRecognizer(
      script: TextRecognitionScript.latin,
    );

    try {
      final result = await recognizer.processImage(
        InputImage.fromFilePath(path),
      );
      return result.text;
    } finally {
      await recognizer.close();
    }
  }
}
