import 'dart:io';

import 'package:path_provider/path_provider.dart';

class ContextSizeSettings {
  static const int defaultContextSize = 1024;
  static const List<int> supportedContextSizes = [512, 1024, 2048];
}

class ContextSizeStore {
  static const String _fileName = 'english_professor_context_size.txt';

  final Future<Directory> Function() _directoryProvider;

  ContextSizeStore({
    Future<Directory> Function()? directoryProvider,
  }) : _directoryProvider = directoryProvider ?? getApplicationSupportDirectory;

  Future<int> load() async {
    final file = await _settingsFile();
    if (!await file.exists()) return ContextSizeSettings.defaultContextSize;

    final value = int.tryParse((await file.readAsString()).trim());
    if (value == null ||
        !ContextSizeSettings.supportedContextSizes.contains(value)) {
      throw const FormatException('Saved context size is invalid.');
    }

    return value;
  }

  Future<void> save(int contextSize) async {
    if (!ContextSizeSettings.supportedContextSizes.contains(contextSize)) {
      throw ArgumentError.value(contextSize, 'contextSize', 'Unsupported size');
    }

    final file = await _settingsFile();
    await file.parent.create(recursive: true);

    final temporaryFile = File('${file.path}.tmp');
    await temporaryFile.writeAsString('$contextSize', flush: true);
    await temporaryFile.rename(file.path);
  }

  Future<File> _settingsFile() async {
    final directory = await _directoryProvider();
    return File('${directory.path}${Platform.pathSeparator}$_fileName');
  }
}
