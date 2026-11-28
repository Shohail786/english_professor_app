import 'dart:io';

import 'package:english_professor/services/document_text_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory temporaryDirectory;
  late DocumentTextService service;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'english_professor_documents_',
    );
    service = DocumentTextService();
  });

  tearDown(() async {
    await temporaryDirectory.delete(recursive: true);
  });

  test('extracts text from a local text file', () async {
    final file = File('${temporaryDirectory.path}\\lesson.txt');
    await file.writeAsString('Present perfect describes experience.');

    final result = await service.extract(
      path: file.path,
      fileName: 'lesson.txt',
    );

    expect(result.text, 'Present perfect describes experience.');
    expect(result.wasTruncated, isFalse);
  });

  test('limits extracted content to fit the local model context', () async {
    final file = File('${temporaryDirectory.path}\\lesson.txt');
    await file.writeAsString('a' * (DocumentTextService.maxCharacters + 1));

    final result = await service.extract(
      path: file.path,
      fileName: 'lesson.txt',
    );

    expect(result.text.length, DocumentTextService.maxCharacters);
    expect(result.wasTruncated, isTrue);
  });

  test('rejects unsupported formats explicitly', () async {
    final file = File('${temporaryDirectory.path}\\lesson.xlsx');
    await file.writeAsString('not supported');

    expect(
      () => service.extract(path: file.path, fileName: 'lesson.xlsx'),
      throwsFormatException,
    );
  });

  test('reports files that contain no readable text', () async {
    final file = File('${temporaryDirectory.path}\\empty.txt');
    await file.writeAsString('');

    expect(
      () => service.extract(path: file.path, fileName: 'empty.txt'),
      throwsFormatException,
    );
  });
}
