import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/data/export_dto.dart';
import '../../../core/database/app_database.dart';
import '../../../features/library/domain/recipe.dart';
import '../../calculator/data/recipe_photo_compressor.dart';
import '../domain/user_profile.dart';

class PortableBackupArchive {
  const PortableBackupArchive({required this.fileName, required this.bytes});

  final String fileName;
  final Uint8List bytes;
}

class ValidatedPortableBackup {
  const ValidatedPortableBackup({
    required this.data,
    required this.images,
    required this.warnings,
  });

  final AppExportDto data;
  final Map<String, Uint8List> images;
  final List<String> warnings;
}

class PortableBackupImportResult {
  const PortableBackupImportResult({
    required this.importedCollectionCount,
    required this.importedRecipeCount,
    required this.profileImported,
    required this.warnings,
  });

  final int importedCollectionCount;
  final int importedRecipeCount;
  final bool profileImported;
  final List<String> warnings;
}

class PortableBackupService {
  PortableBackupService({
    required this.database,
    RecipePhotoCompressor? photoCompressor,
  }) : _photoCompressor = photoCompressor ?? RecipePhotoCompressor();

  static const _maxImageBytes = 1024 * 1024;
  static const _maxDataJsonBytes = 10 * 1024 * 1024;
  static const _maxZipBytes = 100 * 1024 * 1024;
  static const _imageReferencePattern = r'^images/[A-Za-z0-9._-]+\.jpg$';
  static const _allowedDataKeys = {
    'schema_version',
    'exported_at',
    'app',
    'profile',
    'collections',
    'recipes',
  };
  static const _appName = 'calculadora_pan';

  final AppDatabase database;
  final RecipePhotoCompressor _photoCompressor;

  Future<PortableBackupArchive> createBackup({required String? userId}) async {
    final exported = await database.exportPortableData(userId: userId);
    final zip = Archive();
    final images = <String, Uint8List>{};

    Map<String, Object?>? profileJson;
    final profile = exported.profile;
    if (profile != null) {
      profileJson = profile.toJson();
      final photoPath = profile.localPhotoPath;
      final archivedPath = photoPath == null
          ? null
          : await _addPhoto(
              images,
              photoPath,
              'images/profile.jpg',
              forceCompress: true,
            );
      final thumbnailPath = archivedPath == null
          ? null
          : await _addOptionalThumbnail(
              images,
              profile.localPhotoThumbnailPath,
              'images/profile_thumb.jpg',
            );
      profileJson
        ..['localPhotoPath'] = archivedPath
        ..['localPhotoThumbnailPath'] = thumbnailPath;
    }

    final recipeJson = <Map<String, Object?>>[];
    for (final recipe in exported.recipes) {
      final json = recipe.toJson();
      final photoPath = recipe.localPhotoPath;
      final archivedPath = photoPath == null
          ? null
          : await _addPhoto(
              images,
              photoPath,
              'images/${recipe.id}.jpg',
              forceCompress: true,
            );
      final thumbnailPath = archivedPath == null
          ? null
          : await _addOptionalThumbnail(
              images,
              recipe.localPhotoThumbnailPath,
              'images/${recipe.id}_thumb.jpg',
            );
      json
        ..['localPhotoPath'] = archivedPath
        ..['localPhotoThumbnailPath'] = thumbnailPath;
      recipeJson.add(json);
    }

    final data = <String, Object?>{
      'schema_version': 1,
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'app': _appName,
      'profile': profileJson,
      'collections': exported.collections.map((item) => item.toJson()).toList(),
      'recipes': recipeJson,
    };
    final dataBytes = Uint8List.fromList(utf8.encode(jsonEncode(data)));
    if (dataBytes.length > _maxDataJsonBytes) {
      throw const FormatException(
        'Los datos del respaldo son demasiado grandes.',
      );
    }
    zip.addFile(ArchiveFile.bytes('data.json', dataBytes));
    for (final entry in images.entries) {
      zip.addFile(ArchiveFile.bytes(entry.key, entry.value));
    }

    final now = DateTime.now();
    final date =
        '${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';
    final zipBytes = ZipEncoder().encodeBytes(
      zip,
      level: DeflateLevel.bestCompression,
    );
    if (zipBytes.length > _maxZipBytes) {
      throw const FormatException(
        'El respaldo supera el tamaño máximo permitido de 100 MB.',
      );
    }
    return PortableBackupArchive(
      fileName: 'backup_panaderia_$date.zip',
      bytes: zipBytes,
    );
  }

  Future<ValidatedPortableBackup> validateBackup(List<int> zipBytes) async {
    if (zipBytes.isEmpty || zipBytes.length > _maxZipBytes) {
      throw const FormatException(
        'El archivo ZIP está vacío o supera el tamaño máximo permitido.',
      );
    }

    final archive = _decodeArchive(zipBytes);
    final entries = <String, ArchiveFile>{};
    for (final entry in archive) {
      if (entry.isSymbolicLink || entry.name.contains(r'\')) {
        throw const FormatException('El ZIP contiene una ruta no permitida.');
      }
      if (entry.isDirectory && entry.name == 'images/') continue;
      final isData = entry.name == 'data.json';
      final isImage = entry.name.startsWith('images/');
      if (isImage && entry.size > _maxImageBytes) {
        throw FormatException(
          'La imagen "${entry.name}" supera el límite de 1 MB.',
        );
      }
      if (!entry.isFile ||
          (!isData && !isImage) ||
          (isImage && !RegExp(_imageReferencePattern).hasMatch(entry.name)) ||
          entry.name.startsWith('/') ||
          entry.name.split('/').any((part) => part == '.' || part == '..')) {
        throw const FormatException(
          'El ZIP contiene archivos o rutas no permitidos.',
        );
      }
      if (entries.containsKey(entry.name)) {
        throw FormatException(
          'El ZIP contiene una ruta duplicada: ${entry.name}',
        );
      }
      entries[entry.name] = entry;
    }

    final dataFile = entries['data.json'];
    if (dataFile == null) {
      throw const FormatException('El ZIP no contiene data.json.');
    }
    if (dataFile.size > _maxDataJsonBytes) {
      throw const FormatException('El archivo data.json es demasiado grande.');
    }
    final dataBytes = dataFile.readBytes();
    if (dataBytes == null) {
      throw const FormatException('No se pudo leer data.json.');
    }

    final warnings = <String>[];
    final decoded = jsonDecode(utf8.decode(dataBytes));
    if (decoded is! Map) {
      throw const FormatException('data.json debe contener un objeto JSON.');
    }
    final json = Map<String, Object?>.from(decoded);
    final missingKeys = _allowedDataKeys.difference(json.keys.toSet());
    if (missingKeys.isNotEmpty) {
      throw FormatException(
        'Faltan llaves obligatorias en data.json: ${missingKeys.join(', ')}.',
      );
    }
    if (json.keys.toSet().difference(_allowedDataKeys).isNotEmpty) {
      throw const FormatException(
        'data.json no coincide con la estructura del respaldo portátil.',
      );
    }
    final version = json['schema_version'];
    if (version is! int || version != 1) {
      throw FormatException('Versión de respaldo no soportada: $version.');
    }
    if (json['app'] != _appName) {
      throw const FormatException(
        'El respaldo no pertenece a Calculadora de Pan.',
      );
    }
    final exportedAt = json['exported_at'];
    if (exportedAt is! String || DateTime.tryParse(exportedAt) == null) {
      throw const FormatException('La fecha exported_at no es válida.');
    }
    if (json['collections'] is! List || json['recipes'] is! List) {
      throw const FormatException(
        'collections y recipes deben ser listas en data.json.',
      );
    }
    if (json['profile'] != null && json['profile'] is! Map) {
      throw const FormatException('profile debe ser un objeto o null.');
    }

    final imageBytes = <String, Uint8List>{};
    if (json['profile'] != null) {
      final profile = Map<String, Object?>.from(json['profile']! as Map);
      await _validatePhotoReferences(
        profile,
        entries,
        imageBytes,
        warnings,
        label: 'perfil',
      );
      json['profile'] = profile;
    }

    final rawRecipes = json['recipes']! as List;
    final recipeMaps = <Map<String, Object?>>[];
    for (var index = 0; index < rawRecipes.length; index++) {
      final value = rawRecipes[index];
      if (value is! Map) {
        throw FormatException('La receta ${index + 1} no es un objeto válido.');
      }
      final recipe = Map<String, Object?>.from(value);
      await _validatePhotoReferences(
        recipe,
        entries,
        imageBytes,
        warnings,
        label: 'receta ${recipe['title'] ?? index + 1}',
      );
      recipeMaps.add(recipe);
    }
    json['recipes'] = recipeMaps;

    final data = AppExportDto.fromJson({
      ...json,
      'calculations': const <Object?>[],
    });
    final collectionIds = data.collections.map((item) => item.id).toSet();
    if (collectionIds.length != data.collections.length ||
        data.recipes.map((item) => item.id).toSet().length !=
            data.recipes.length) {
      throw const FormatException(
        'El respaldo contiene IDs de colecciones o recetas duplicados.',
      );
    }
    for (final recipe in data.recipes) {
      if (recipe.collectionId != null &&
          !collectionIds.contains(recipe.collectionId)) {
        throw FormatException(
          'La receta "${recipe.title}" referencia una colección inexistente.',
        );
      }
    }
    return ValidatedPortableBackup(
      data: data,
      images: imageBytes,
      warnings: List.unmodifiable(warnings),
    );
  }

  Future<PortableBackupImportResult> importBackup(
    ValidatedPortableBackup backup, {
    required bool replaceExisting,
    required String? userId,
  }) async {
    final previous = replaceExisting
        ? await database.exportData()
        : const AppExportDto();
    final localImagePaths = <String, String>{};
    final createdFiles = <String>[];
    if (backup.images.isNotEmpty) {
      final directory = await getApplicationDocumentsDirectory();
      final photoDirectory = Directory(
        '${directory.path}${Platform.pathSeparator}recipe_photos',
      );
      await photoDirectory.create(recursive: true);
      final importId = const Uuid().v4();
      for (final entry in backup.images.entries) {
        final basename = entry.key.split('/').last;
        final path =
            '${photoDirectory.path}${Platform.pathSeparator}${importId}_$basename';
        await File(path).writeAsBytes(entry.value, flush: true);
        localImagePaths[entry.key] = path;
        createdFiles.add(path);
      }
    }

    String? localPath(String? reference) =>
        reference == null ? null : localImagePaths[reference];
    final profile = backup.data.profile;
    final importData = AppExportDto(
      profile: profile == null
          ? null
          : _copyProfile(
              profile,
              localPhotoPath: localPath(profile.localPhotoPath),
              localPhotoThumbnailPath: localPath(
                profile.localPhotoThumbnailPath,
              ),
            ),
      collections: backup.data.collections,
      recipes: backup.data.recipes
          .map(
            (recipe) => _copyRecipe(
              recipe,
              localPhotoPath: localPath(recipe.localPhotoPath),
              localPhotoThumbnailPath: localPath(
                recipe.localPhotoThumbnailPath,
              ),
            ),
          )
          .toList(),
    );

    try {
      final imported = await database.importPortableData(
        importData,
        replaceExisting: replaceExisting,
        userId: userId,
        enqueueCloudinaryDeletions: userId != null,
      );
      final retainedReferences = <String>{};
      if (imported.profileImported && profile != null) {
        if (profile.localPhotoPath != null) {
          retainedReferences.add(profile.localPhotoPath!);
        }
        if (profile.localPhotoThumbnailPath != null) {
          retainedReferences.add(profile.localPhotoThumbnailPath!);
        }
      }
      for (final recipe in backup.data.recipes) {
        if (!imported.importedRecipeIds.contains(recipe.id)) continue;
        if (recipe.localPhotoPath != null) {
          retainedReferences.add(recipe.localPhotoPath!);
        }
        if (recipe.localPhotoThumbnailPath != null) {
          retainedReferences.add(recipe.localPhotoThumbnailPath!);
        }
      }
      final retainedLocalPaths = retainedReferences
          .map((reference) => localImagePaths[reference])
          .whereType<String>()
          .toSet();
      final cleanupWarnings = <String>[];
      for (final path in createdFiles) {
        if (retainedLocalPaths.contains(path)) continue;
        await _deleteFile(path, cleanupWarnings);
      }
      if (replaceExisting) {
        final previousPaths = {
          for (final recipe in previous.recipes)
            if (recipe.localPhotoPath != null) recipe.localPhotoPath!,
          for (final recipe in previous.recipes)
            if (recipe.localPhotoThumbnailPath != null)
              recipe.localPhotoThumbnailPath!,
          if (previous.profile?.localPhotoPath != null)
            previous.profile!.localPhotoPath!,
          if (previous.profile?.localPhotoThumbnailPath != null)
            previous.profile!.localPhotoThumbnailPath!,
        };
        for (final path in previousPaths.difference(retainedLocalPaths)) {
          await _deleteFile(path, cleanupWarnings);
        }
      }
      return PortableBackupImportResult(
        importedCollectionCount: imported.importedCollectionIds.length,
        importedRecipeCount: imported.importedRecipeIds.length,
        profileImported: imported.profileImported,
        warnings: [...backup.warnings, ...cleanupWarnings],
      );
    } on Object {
      for (final path in createdFiles) {
        await _deleteFile(path, <String>[]);
      }
      rethrow;
    }
  }

  Archive _decodeArchive(List<int> bytes) {
    try {
      return ZipDecoder().decodeBytes(bytes, verify: true);
    } on Object catch (error) {
      throw FormatException('El archivo no es un ZIP válido: $error');
    }
  }

  Future<void> _validatePhotoReferences(
    Map<String, Object?> json,
    Map<String, ArchiveFile> entries,
    Map<String, Uint8List> imageBytes,
    List<String> warnings, {
    required String label,
  }) async {
    for (final key in const ['localPhotoPath', 'localPhotoThumbnailPath']) {
      final reference = json[key];
      if (reference == null) continue;
      if (reference is! String ||
          !RegExp(_imageReferencePattern).hasMatch(reference)) {
        throw FormatException('$label contiene una ruta de imagen no válida.');
      }
      final entry = entries[reference];
      if (entry == null) {
        warnings.add('$label: falta la imagen "$reference"; se omitió.');
        json[key] = null;
        continue;
      }
      if (entry.size > _maxImageBytes) {
        warnings.add('$label: "$reference" supera 1 MB y se omitió.');
        json[key] = null;
        continue;
      }
      final content = entry.readBytes();
      if (content == null) {
        warnings.add('$label: no se pudo leer "$reference"; se omitió.');
        json[key] = null;
        continue;
      }
      imageBytes[reference] = content;
    }
  }

  Future<String?> _addPhoto(
    Map<String, Uint8List> images,
    String sourcePath,
    String archivePath, {
    bool forceCompress = false,
  }) async {
    final file = File(sourcePath);
    if (!await file.exists()) return null;
    if (!forceCompress && await file.length() <= _maxImageBytes) {
      images[archivePath] = await file.readAsBytes();
      return archivePath;
    }

    ProcessedRecipePhoto? compressed;
    try {
      compressed = await _photoCompressor.compress(sourcePath);
      final bytes = await File(compressed.imagePath).readAsBytes();
      if (bytes.length > _maxImageBytes) {
        throw const FormatException(
          'Una fotografía del respaldo supera 1 MB después de comprimir.',
        );
      }
      images[archivePath] = bytes;
      return archivePath;
    } finally {
      if (compressed != null) {
        for (final path in [compressed.imagePath, compressed.thumbnailPath]) {
          final file = File(path);
          if (await file.exists()) await file.delete();
        }
      }
    }
  }

  Future<String?> _addOptionalThumbnail(
    Map<String, Uint8List> images,
    String? sourcePath,
    String archivePath,
  ) async {
    if (sourcePath == null) return null;
    return _addPhoto(images, sourcePath, archivePath);
  }

  UserProfile _copyProfile(
    UserProfile profile, {
    required String? localPhotoPath,
    required String? localPhotoThumbnailPath,
  }) => UserProfile(
    id: profile.id,
    uid: profile.uid,
    userId: profile.userId,
    fullName: profile.fullName,
    phone: profile.phone,
    bakeryName: profile.bakeryName,
    photoUrl: profile.photoUrl,
    photoPublicId: profile.photoPublicId,
    localPhotoPath: localPhotoPath,
    localPhotoThumbnailPath: localPhotoThumbnailPath,
    syncStatus: profile.syncStatus,
    createdAt: profile.createdAt,
    updatedAt: profile.updatedAt,
  );

  Recipe _copyRecipe(
    Recipe recipe, {
    required String? localPhotoPath,
    required String? localPhotoThumbnailPath,
  }) => Recipe(
    id: recipe.id,
    userId: recipe.userId,
    collectionId: recipe.collectionId,
    title: recipe.title,
    notes: recipe.notes,
    mode: recipe.mode,
    ingredientsList: recipe.ingredientsList,
    prefermentData: recipe.prefermentData,
    yieldConfig: recipe.yieldConfig,
    portioningConfig: recipe.portioningConfig,
    summaryRows: recipe.summaryRows,
    summaryMode: recipe.summaryMode,
    scaleFactor: recipe.scaleFactor,
    hydrationPercent: recipe.hydrationPercent,
    hydrationDiagnostic: recipe.hydrationDiagnostic,
    bakedMassGrams: recipe.bakedMassGrams,
    totalMassGrams: recipe.totalMassGrams,
    latitude: recipe.latitude,
    longitude: recipe.longitude,
    locationName: recipe.locationName,
    photoUrl: recipe.photoUrl,
    photoPublicId: recipe.photoPublicId,
    localPhotoPath: localPhotoPath,
    localPhotoThumbnailPath: localPhotoThumbnailPath,
    syncStatus: recipe.syncStatus,
    createdAt: recipe.createdAt,
    updatedAt: recipe.updatedAt,
  );

  Future<void> _deleteFile(String path, List<String> warnings) async {
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } on FileSystemException catch (error) {
      warnings.add('No se pudo limpiar el archivo local "$path": $error');
    }
  }
}
