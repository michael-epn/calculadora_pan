import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:calculadora_pan/core/database/app_database.dart';
import 'package:calculadora_pan/core/database/sync_status.dart';
import 'package:calculadora_pan/features/account/data/portable_backup_service.dart';
import 'package:calculadora_pan/features/account/domain/user_profile.dart';
import 'package:calculadora_pan/features/calculator/data/recipe_photo_compressor.dart';
import 'package:calculadora_pan/features/library/domain/bread_collection.dart';
import 'package:calculadora_pan/features/library/domain/recipe.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase database;
  late PortableBackupService service;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    service = PortableBackupService(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  test('exports the portable schema and round-trips the ZIP', () async {
    final collection = _collection('collection-1', 'Masa madre');
    await database.saveProfile(
      UserProfile(
        uid: 'guest',
        fullName: 'Ana Panadera',
        phone: '5550100',
        syncStatus: SyncStatus.synced,
      ),
    );
    await database.saveCollection(collection);
    await database.saveRecipe(_recipe('recipe-1', collection.id, 'Pan rural'));

    final result = await service.createBackup(userId: null);
    final archive = ZipDecoder().decodeBytes(result.bytes, verify: true);
    final data = jsonDecode(
      utf8.decode(archive.findFile('data.json')!.content),
    ) as Map<String, Object?>;

    expect(result.fileName, matches(RegExp(r'^backup_panaderia_\d{8}\.zip$')));
    expect(data.keys.toSet(), {
      'schema_version',
      'exported_at',
      'app',
      'profile',
      'collections',
      'recipes',
    });
    expect(data['schema_version'], 1);
    expect(data['app'], 'calculadora_pan');
    expect(DateTime.tryParse(data['exported_at']! as String), isNotNull);
    expect((data['profile']! as Map)['fullName'], 'Ana Panadera');
    expect(data['collections'], hasLength(1));
    expect(data['recipes'], hasLength(1));

    final validated = await service.validateBackup(result.bytes);
    expect(validated.data.recipes.single.title, 'Pan rural');
    expect(validated.warnings, isEmpty);
  });

  test(
    'includes compressed profile and recipe images under relative paths',
    () async {
      final directory = await Directory.systemTemp.createTemp('pan-backup-');
      final profilePath =
          '${directory.path}${Platform.pathSeparator}profile.jpg';
      final recipePath = '${directory.path}${Platform.pathSeparator}recipe.jpg';
      await File(profilePath).writeAsBytes([1, 2, 3]);
      await File(recipePath).writeAsBytes([4, 5, 6]);
      final collection = _collection('collection-image', 'Fotos');
      await database.saveProfile(
        UserProfile(
          uid: 'guest',
          fullName: 'Panadera',
          phone: '5550100',
          localPhotoPath: profilePath,
        ),
      );
      await database.saveCollection(collection);
      await database.saveRecipe(
        _recipe(
          'recipe-image',
          collection.id,
          'Pan con foto',
          localPhotoPath: recipePath,
        ),
      );

      try {
        final backup = await PortableBackupService(
          database: database,
          photoCompressor: _CopyingPhotoCompressor(),
        ).createBackup(userId: null);
        final zip = ZipDecoder().decodeBytes(backup.bytes);
        final data = jsonDecode(
          utf8.decode(zip.findFile('data.json')!.content),
        ) as Map<String, Object?>;
        expect(zip.findFile('images/profile.jpg')?.content, [1, 2, 3]);
        expect(zip.findFile('images/recipe-image.jpg')?.content, [4, 5, 6]);
        expect(
          (data['profile']! as Map)['localPhotoPath'],
          'images/profile.jpg',
        );
        expect(
          ((data['recipes']! as List).single as Map)['localPhotoPath'],
          'images/recipe-image.jpg',
        );
      } finally {
        await directory.delete(recursive: true);
      }
    },
  );

  test('rejects invalid ZIP data', () async {
    await expectLater(
      service.validateBackup([1, 2, 3]),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'rejects unsupported schema versions and missing required keys',
    () async {
      final unsupported = _validEnvelope()..['schema_version'] = 2;
      await expectLater(
        service.validateBackup(_zipData(unsupported)),
        throwsA(isA<FormatException>()),
      );
      final missingCollections = _validEnvelope()..remove('collections');
      await expectLater(
        service.validateBackup(_zipData(missingCollections)),
        throwsA(isA<FormatException>()),
      );
    },
  );

  test(
    'warns about missing referenced images without touching the database',
    () async {
      final recipe = _recipe(
        'recipe-photo',
        'collection-photo',
        'Pan fotografiado',
        localPhotoPath: 'images/recipe-photo.jpg',
      );
      final backup = await service.validateBackup(
        _zipData(
          _validEnvelope(
            collections: [_collection('collection-photo', 'Fotos').toJson()],
            recipes: [recipe.toJson()],
          ),
        ),
      );

      expect(backup.warnings, hasLength(1));
      expect(backup.data.recipes.single.localPhotoPath, isNull);
      expect(await database.hasPortableLibraryData(), isFalse);
    },
  );

  test('merge preserves duplicate IDs and adds only new records', () async {
    final collection = _collection('collection-merge', 'Original');
    final recipe = _recipe('recipe-merge', collection.id, 'Original');
    final initialBackup = await service.validateBackup(
      _zipData(
        _validEnvelope(
          collections: [collection.toJson()],
          recipes: [recipe.toJson()],
        ),
      ),
    );

    final firstImport = await service.importBackup(
      initialBackup,
      replaceExisting: false,
      userId: 'firebase-user',
    );
    expect(firstImport.importedCollectionCount, 1);
    expect(firstImport.importedRecipeCount, 1);

    final additionalCollection = _collection('collection-added', 'Nueva');
    final additionalRecipe = _recipe(
      'recipe-added',
      additionalCollection.id,
      'Añadida',
    );
    final mergedBackup = await service.validateBackup(
      _zipData(
        _validEnvelope(
          collections: [collection.toJson(), additionalCollection.toJson()],
          recipes: [recipe.toJson(), additionalRecipe.toJson()],
        ),
      ),
    );
    final duplicate = await service.importBackup(
      mergedBackup,
      replaceExisting: false,
      userId: 'firebase-user',
    );
    expect(duplicate.importedCollectionCount, 1);
    expect(duplicate.importedRecipeCount, 1);
    final savedRecipe = await database.watchRecipe(recipe.id).first;
    expect(savedRecipe?.title, 'Original');
    expect(savedRecipe?.userId, 'firebase-user');
    expect(savedRecipe?.syncStatus, SyncStatus.pendingCreate);
    expect(
      (await database.watchRecipe(additionalRecipe.id).first)?.title,
      'Añadida',
    );
  });

  test(
    'replace removes old records and queues old Cloudinary images',
    () async {
      final oldCollection = _collection('collection-old', 'Antigua');
      await database.saveCollection(oldCollection);
      await database.saveRecipe(
        _recipe(
          'recipe-old',
          oldCollection.id,
          'Receta antigua',
          photoPublicId: 'recipes/old-photo',
        ),
      );

      final newCollection = _collection('collection-new', 'Nueva');
      final newRecipe = _recipe('recipe-new', newCollection.id, 'Receta nueva');
      final backup = await service.validateBackup(
        _zipData(
          _validEnvelope(
            collections: [newCollection.toJson()],
            recipes: [newRecipe.toJson()],
          ),
        ),
      );

      final result = await service.importBackup(
        backup,
        replaceExisting: true,
        userId: 'firebase-user',
      );

      expect(result.importedRecipeCount, 1);
      expect(await database.watchRecipe('recipe-old').first, isNull);
      expect(
        (await database.watchRecipe('recipe-new').first)?.userId,
        'firebase-user',
      );
      expect(
        (await database.getPendingCloudinaryDeletions()).map(
          (item) => item.publicId,
        ),
        ['recipes/old-photo'],
      );
    },
  );
}

BreadCollection _collection(String id, String name) => BreadCollection(
  id: id,
  name: name,
  syncStatus: SyncStatus.synced,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

Recipe _recipe(
  String id,
  String collectionId,
  String title, {
  String? localPhotoPath,
  String? photoPublicId,
}) => Recipe(
  id: id,
  collectionId: collectionId,
  title: title,
  mode: RecipeMode.fromScratch,
  ingredientsList: const [RecipeIngredient(name: 'Harina', grams: 500)],
  yieldConfig: const YieldConfig(
    type: YieldType.byUnit,
    targetValue: 1,
    unit: 'pieza',
  ),
  totalMassGrams: 500,
  localPhotoPath: localPhotoPath,
  photoPublicId: photoPublicId,
  syncStatus: SyncStatus.synced,
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
);

Map<String, Object?> _validEnvelope({
  List<Map<String, Object?>> collections = const [],
  List<Map<String, Object?>> recipes = const [],
}) => {
  'schema_version': 1,
  'exported_at': DateTime.utc(2026, 1, 1).toIso8601String(),
  'app': 'calculadora_pan',
  'profile': null,
  'collections': collections,
  'recipes': recipes,
};

Uint8List _zipData(Map<String, Object?> data) {
  final archive = Archive()
    ..addFile(ArchiveFile.bytes('data.json', utf8.encode(jsonEncode(data))));
  return ZipEncoder().encodeBytes(archive);
}

class _CopyingPhotoCompressor extends RecipePhotoCompressor {
  @override
  Future<ProcessedRecipePhoto> compress(String sourcePath) async {
    final imagePath = '$sourcePath.compressed';
    final thumbnailPath = '$sourcePath.thumbnail';
    await File(sourcePath).copy(imagePath);
    await File(sourcePath).copy(thumbnailPath);
    return ProcessedRecipePhoto(
      imagePath: imagePath,
      thumbnailPath: thumbnailPath,
    );
  }
}
