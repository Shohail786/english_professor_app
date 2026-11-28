import 'dart:io';

import 'package:english_professor/services/context_size_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory temporaryDirectory;
  late ContextSizeStore store;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'english_professor_context_',
    );
    store = ContextSizeStore(
      directoryProvider: () async => temporaryDirectory,
    );
  });

  tearDown(() async {
    await temporaryDirectory.delete(recursive: true);
  });

  test('defaults to 1024 and persists supported selections', () async {
    expect(await store.load(), ContextSizeSettings.defaultContextSize);

    await store.save(512);
    await store.save(2048);

    expect(await store.load(), 2048);
  });

  test('rejects unsupported context sizes', () async {
    await expectLater(store.save(4096), throwsArgumentError);
  });
}
