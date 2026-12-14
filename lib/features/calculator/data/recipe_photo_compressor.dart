import 'dart:async';
import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class ProcessedRecipePhoto {
  const ProcessedRecipePhoto({
    required this.imagePath,
    required this.thumbnailPath,
  });

  final String imagePath;
  final String thumbnailPath;
}

class RecipePhotoCompressionException implements Exception {
  const RecipePhotoCompressionException(this.message);

  final String message;

  @override
  String toString() => message;
}

class RecipePhotoCompressor {
  static const _maxBytes = 1024 * 1024;
  static const _timeLimit = Duration(seconds: 2);

  Future<ProcessedRecipePhoto> compress(String sourcePath) async {
    final stopwatch = Stopwatch()..start();
    final directory = await getApplicationDocumentsDirectory();
    final photoDirectory = Directory(
      '${directory.path}${Platform.pathSeparator}recipe_photos',
    );
    await photoDirectory.create(recursive: true);

    final id = const Uuid().v4();
    final createdFiles = <String>[];
    try {
      String? compressedPath;
      const attempts = [
        (1080, 82),
        (1080, 65),
        (900, 60),
        (720, 50),
        (540, 40),
        (360, 30),
      ];
      for (final (edge, quality) in attempts) {
        final target = _path(photoDirectory, '${id}_$edge-$quality.jpg');
        createdFiles.add(target);
        final compressed = await _compressToFile(
          sourcePath,
          target,
          edge: edge,
          quality: quality,
          stopwatch: stopwatch,
        );
        if (await File(compressed).length() <= _maxBytes) {
          compressedPath = compressed;
          break;
        }
        await File(compressed).delete();
        createdFiles.remove(compressed);
      }

      if (compressedPath == null) {
        throw const RecipePhotoCompressionException(
          'No se pudo comprimir la fotografía a 1 MB o menos en 2 segundos.',
        );
      }

      final thumbnailTarget = _path(photoDirectory, '${id}_thumbnail.jpg');
      createdFiles.add(thumbnailTarget);
      final thumbnailPath = await _compressToFile(
        compressedPath,
        thumbnailTarget,
        edge: 320,
        quality: 60,
        stopwatch: stopwatch,
      );
      if (await File(thumbnailPath).length() > _maxBytes) {
        throw const RecipePhotoCompressionException(
          'No se pudo generar una miniatura optimizada de 1 MB o menos.',
        );
      }
      return ProcessedRecipePhoto(
        imagePath: compressedPath,
        thumbnailPath: thumbnailPath,
      );
    } on Object {
      for (final path in createdFiles) {
        final file = File(path);
        if (await file.exists()) await file.delete();
      }
      rethrow;
    }
  }

  Future<String> _compressToFile(
    String sourcePath,
    String targetPath, {
    required int edge,
    required int quality,
    required Stopwatch stopwatch,
  }) async {
    final remaining = _timeLimit - stopwatch.elapsed;
    if (remaining <= Duration.zero) {
      throw const RecipePhotoCompressionException(
        'La compresión de la fotografía superó el límite de 2 segundos.',
      );
    }
    try {
      final compressed = await FlutterImageCompress.compressAndGetFile(
        sourcePath,
        targetPath,
        minWidth: edge,
        minHeight: edge,
        quality: quality,
        format: CompressFormat.jpeg,
        keepExif: false,
      ).timeout(remaining);
      if (compressed == null) {
        throw const RecipePhotoCompressionException(
          'El compresor no generó un archivo de imagen.',
        );
      }
      return compressed.path;
    } on TimeoutException {
      throw const RecipePhotoCompressionException(
        'La compresión de la fotografía superó el límite de 2 segundos.',
      );
    }
  }

  String _path(Directory directory, String fileName) =>
      '${directory.path}${Platform.pathSeparator}$fileName';
}
