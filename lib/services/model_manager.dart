import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class ModelManager {
  static const String modelUrl =
      'https://huggingface.co/mdamirshohail786/english-professor-gguf/resolve/main/english_professor_q4_k_m.gguf';

  static const String modelName = 'english_professor_q4_k_m.gguf';

  // Optional: paste the SHA-256 hash of the exact uploaded GGUF here.
  // When empty, the app checks the GGUF file signature and minimum size only.
  static const String expectedSha256 = '';

  static const int minimumModelBytes = 1000 * 1000 * 1000;

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(minutes: 90),
      sendTimeout: const Duration(minutes: 2),
      followRedirects: true,
      maxRedirects: 5,
    ),
  );

  Future<String> getModelPath() async {
    final support = await getApplicationSupportDirectory();
    final modelDirectory = Directory('${support.path}/models');
    if (!await modelDirectory.exists()) {
      await modelDirectory.create(recursive: true);
    }
    return '${modelDirectory.path}/$modelName';
  }

  Future<bool> verifyModel(String path) async {
    final file = File(path);
    if (!await file.exists()) return false;

    final length = await file.length();
    if (length < minimumModelBytes) return false;

    // GGUF files begin with the ASCII signature "GGUF".
    final handle = await file.open();
    try {
      final header = await handle.read(4);
      if (header.length != 4 ||
          header[0] != 0x47 ||
          header[1] != 0x47 ||
          header[2] != 0x55 ||
          header[3] != 0x46) {
        return false;
      }
    } finally {
      await handle.close();
    }

    if (expectedSha256.isNotEmpty) {
      final digest = await sha256.bind(file.openRead()).first;
      if (digest.toString().toLowerCase() !=
          expectedSha256.toLowerCase()) {
        return false;
      }
    }

    return true;
  }

  Future<bool> isModelDownloaded() async {
    final path = await getModelPath();
    return verifyModel(path);
  }

  Future<String> ensureModel({
    required void Function(double progress, int received, int total)
        onProgress,
    CancelToken? cancelToken,
  }) async {
    final path = await getModelPath();
    final destination = File(path);

    if (await verifyModel(path)) return path;

    if (await destination.exists()) {
      await destination.delete();
    }

    final partial = File('$path.part');
    if (await partial.exists()) {
      await partial.delete();
    }

    try {
      await _dio.download(
        modelUrl,
        partial.path,
        cancelToken: cancelToken,
        deleteOnError: true,
        onReceiveProgress: (received, total) {
          onProgress(
            total > 0 ? received / total : 0,
            received,
            total,
          );
        },
        options: Options(
          headers: const {
            'User-Agent': 'EnglishProfessor-Flutter/1.0',
          },
        ),
      );

      if (!await verifyModel(partial.path)) {
        throw Exception(
          'Downloaded file failed GGUF validation. Check the Hugging Face file and SHA-256 setting.',
        );
      }

      await partial.rename(path);
      return path;
    } catch (_) {
      if (await partial.exists()) {
        await partial.delete();
      }
      rethrow;
    }
  }
}
