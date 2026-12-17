import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../data/export_dto.dart';
import '../../features/account/domain/user_profile.dart';
import '../../features/calculator/domain/calculation_cache_item.dart';
import '../../features/calculator/domain/calculator_engine.dart';
import '../../features/library/domain/bread_collection.dart';
import '../../features/library/domain/recipe.dart';
import 'sync_status.dart';

part 'app_database.g.dart';

@DataClassName('UserProfileRow')
class UserProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get uid => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get fullName => text()();
  TextColumn get phone => text()();
  TextColumn get bakeryName => text().nullable()();
  TextColumn get photoUrl => text().nullable()();
  TextColumn get photoPublicId => text().nullable()();
  TextColumn get localPhotoPath => text().nullable()();
  TextColumn get localPhotoThumbnailPath => text().nullable()();
  TextColumn get syncStatus => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('BreadCollectionRow')
class BreadCollections extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get name => text()();
  IntColumn get recipeCount => integer().withDefault(const Constant(0))();
  TextColumn get syncStatus => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('RecipeRow')
@TableIndex(
  name: 'recipes_collection_updated_idx',
  columns: {#collectionId, #updatedAt},
)
class Recipes extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get collectionId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get mode => text()();
  TextColumn get ingredientsList => text()();
  TextColumn get prefermentData => text().nullable()();
  TextColumn get yieldConfig => text()();
  TextColumn get portioningConfig => text().nullable()();
  TextColumn get summaryRows => text().nullable()();
  TextColumn get summaryMode => text().nullable()();
  RealColumn get scaleFactor => real().withDefault(const Constant(1))();
  RealColumn get hydrationPercent => real().nullable()();
  TextColumn get hydrationDiagnostic => text().nullable()();
  RealColumn get bakedMassGrams => real().nullable()();
  RealColumn get totalMassGrams => real()();
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get locationName => text().nullable()();
  TextColumn get photoUrl => text().nullable()();
  TextColumn get photoPublicId => text().nullable()();
  TextColumn get localPhotoPath => text().nullable()();
  TextColumn get localPhotoThumbnailPath => text().nullable()();
  TextColumn get syncStatus => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class CalculationCache extends Table {
  TextColumn get id => text()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get mode => text()();
  TextColumn get inputSnapshotJson => text()();
  TextColumn get resultSnapshotJson => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class PendingCloudinaryDeletions extends Table {
  TextColumn get id => text()();
  TextColumn get publicId => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class PortableImportResult {
  const PortableImportResult({
    required this.importedCollectionIds,
    required this.importedRecipeIds,
    required this.profileImported,
  });

  final Set<String> importedCollectionIds;
  final Set<String> importedRecipeIds;
  final bool profileImported;
}

@DriftDatabase(
  tables: [
    UserProfiles,
    BreadCollections,
    Recipes,
    CalculationCache,
    PendingCloudinaryDeletions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  static Future<AppDatabase> open() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}calculadora_pan.sqlite',
    );
    return AppDatabase(NativeDatabase.createInBackground(file));
  }

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(recipes, recipes.localPhotoThumbnailPath);
      }
      if (from < 3) {
        await migrator.addColumn(recipes, recipes.portioningConfig);
      }
      if (from < 6) {
        await migrator.addColumn(recipes, recipes.summaryRows);
        await migrator.addColumn(recipes, recipes.summaryMode);
        await migrator.addColumn(recipes, recipes.scaleFactor);
        await migrator.addColumn(recipes, recipes.hydrationPercent);
        await migrator.addColumn(recipes, recipes.hydrationDiagnostic);
        await migrator.addColumn(recipes, recipes.bakedMassGrams);
      }
      if (from < 4) {
        await migrator.alterTable(TableMigration(recipes));
      }
      if (from < 5) {
        await migrator.createTable(pendingCloudinaryDeletions);
      }
    },
  );

  Stream<UserProfile?> watchProfile() =>
      (select(userProfiles)
            ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])
            ..limit(1))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _profileFromRow(row));

  Stream<UserProfile?> watchProfileForUser(String? userId) =>
      (select(userProfiles)
            ..where(
              (row) => userId == null
                  ? row.userId.isNull()
                  : row.userId.equals(userId),
            )
            ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])
            ..limit(1))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _profileFromRow(row));

  Future<UserProfile?> getProfileForUser(String? userId) =>
      (select(userProfiles)
            ..where(
              (row) => userId == null
                  ? row.userId.isNull()
                  : row.userId.equals(userId),
            )
            ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])
            ..limit(1))
          .getSingleOrNull()
          .then((row) => row == null ? null : _profileFromRow(row));

  Stream<List<BreadCollection>> watchCollections() =>
      (select(breadCollections)
            ..where(
              (row) => row.syncStatus.isNotValue(SyncStatus.pendingDelete.name),
            )
            ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
          .watch()
          .map((rows) => rows.map(_collectionFromRow).toList());

  Stream<List<Recipe>> watchRecipes(
    String collectionId, {
    String search = '',
  }) =>
      (select(recipes)
            ..where((row) {
              final collectionFilter = collectionId == allRecipesCollectionId
                  ? const Constant(true)
                  : row.collectionId.equals(collectionId);
              final searchFilter = search.trim().isEmpty
                  ? const Constant(true)
                  : row.title.lower().like(
                      '%${search.trim().toLowerCase().replaceAll('%', r'\%').replaceAll('_', r'\_')}%',
                      escapeChar: r'\',
                    );
              return collectionFilter &
                  searchFilter &
                  row.syncStatus.isNotValue(SyncStatus.pendingDelete.name);
            })
            ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
          .watch()
          .map((rows) => rows.map(_recipeFromRow).toList());

  Stream<Recipe?> watchRecipe(String id) =>
      (select(recipes)..where(
            (row) =>
                row.id.equals(id) &
                row.syncStatus.isNotValue(SyncStatus.pendingDelete.name),
          ))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _recipeFromRow(row));

  Stream<List<CalculationCacheItem>> watchRecentCalculations() =>
      (select(calculationCache)
            ..orderBy([(row) => OrderingTerm.desc(row.timestamp)])
            ..limit(15))
          .watch()
          .map((rows) => rows.map(_cacheItemFromRow).toList());

  Future<void> saveProfile(UserProfile profile) => transaction(() async {
    final previous = await (select(
      userProfiles,
    )..where((row) => row.id.equals(profile.id))).getSingleOrNull();
    if (previous != null && previous.photoPublicId != profile.photoPublicId) {
      await _enqueueCloudinaryDeletion(previous.photoPublicId);
    }
    await into(userProfiles).insertOnConflictUpdate(
      UserProfilesCompanion.insert(
        id: profile.id,
        uid: profile.uid,
        userId: Value(profile.userId),
        fullName: profile.fullName,
        phone: profile.phone,
        bakeryName: Value(profile.bakeryName),
        photoUrl: Value(profile.photoUrl),
        photoPublicId: Value(profile.photoPublicId),
        localPhotoPath: Value(profile.localPhotoPath),
        localPhotoThumbnailPath: Value(profile.localPhotoThumbnailPath),
        syncStatus: profile.syncStatus.name,
        createdAt: profile.createdAt,
        updatedAt: profile.updatedAt,
      ),
    );
  });

  Future<bool> hasGuestLibraryData() async {
    final collectionCount =
        await (selectOnly(breadCollections)
              ..addColumns([breadCollections.id.count()])
              ..where(
                breadCollections.userId.isNull() &
                    breadCollections.id.isNotValue(allRecipesCollectionId) &
                    breadCollections.syncStatus.isNotValue(
                      SyncStatus.pendingDelete.name,
                    ),
              ))
            .map((row) => row.read(breadCollections.id.count()) ?? 0)
            .getSingle();
    if (collectionCount > 0) return true;
    final recipeCount =
        await (selectOnly(recipes)
              ..addColumns([recipes.id.count()])
              ..where(
                recipes.userId.isNull() &
                    recipes.syncStatus.isNotValue(
                      SyncStatus.pendingDelete.name,
                    ),
              ))
            .map((row) => row.read(recipes.id.count()) ?? 0)
            .getSingle();
    return recipeCount > 0;
  }

  Future<void> linkGuestDataToUser(String uid) => transaction(() async {
    final now = DateTime.now().toUtc();
    final guestCollections =
        await (select(breadCollections)..where(
              (row) =>
                  row.userId.isNull() &
                  row.id.isNotValue(allRecipesCollectionId),
            ))
            .get();
    for (final collection in guestCollections) {
      await (update(
        breadCollections,
      )..where((row) => row.id.equals(collection.id))).write(
        BreadCollectionsCompanion(
          userId: Value(uid),
          syncStatus: Value(
            collection.syncStatus == SyncStatus.pendingDelete.name
                ? collection.syncStatus
                : SyncStatus.pendingCreate.name,
          ),
          updatedAt: Value(
            collection.syncStatus == SyncStatus.pendingDelete.name
                ? collection.updatedAt
                : now,
          ),
        ),
      );
    }
    final guestRecipes = await (select(
      recipes,
    )..where((row) => row.userId.isNull())).get();
    for (final recipe in guestRecipes) {
      await (update(recipes)..where((row) => row.id.equals(recipe.id))).write(
        RecipesCompanion(
          userId: Value(uid),
          syncStatus: Value(
            recipe.syncStatus == SyncStatus.pendingDelete.name
                ? recipe.syncStatus
                : SyncStatus.pendingCreate.name,
          ),
          updatedAt: Value(
            recipe.syncStatus == SyncStatus.pendingDelete.name
                ? recipe.updatedAt
                : now,
          ),
        ),
      );
    }
    await (update(userProfiles)..where((row) => row.userId.isNull())).write(
      UserProfilesCompanion(
        uid: Value(uid),
        userId: Value(uid),
        syncStatus: Value(SyncStatus.pendingUpdate.name),
        updatedAt: Value(now),
      ),
    );
  });

  Future<List<BreadCollection>> getCollectionsForSync(String uid) async =>
      (await (select(
            breadCollections,
          )..where((row) => row.userId.equals(uid))).get())
          .map(_collectionFromRow)
          .toList();

  Future<List<Recipe>> getRecipesForSync(String uid) async =>
      (await (select(recipes)..where((row) => row.userId.equals(uid))).get())
          .map(_recipeFromRow)
          .toList();

  Future<void> saveSyncedCollection(BreadCollection collection) =>
      into(breadCollections).insertOnConflictUpdate(
        BreadCollectionsCompanion.insert(
          id: collection.id,
          userId: Value(collection.userId),
          name: collection.name,
          recipeCount: Value(collection.recipeCount),
          syncStatus: SyncStatus.synced.name,
          createdAt: collection.createdAt,
          updatedAt: collection.updatedAt,
        ),
      );

  Future<void> saveSyncedRecipe(Recipe recipe) => transaction(() async {
    final previous = await (select(
      recipes,
    )..where((row) => row.id.equals(recipe.id))).getSingleOrNull();
    final syncedRecipe = Recipe(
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
      localPhotoPath: recipe.localPhotoPath,
      localPhotoThumbnailPath: recipe.localPhotoThumbnailPath,
      syncStatus: SyncStatus.synced,
      createdAt: recipe.createdAt,
      updatedAt: recipe.updatedAt,
    );
    await _insertRecipe(syncedRecipe);
    final collectionIds = <String>{
      if (previous?.collectionId != null) previous!.collectionId!,
      if (syncedRecipe.collectionId != null) syncedRecipe.collectionId!,
    };
    for (final collectionId in collectionIds) {
      await _refreshSyncedCollectionCount(collectionId);
    }
  });

  Future<void> removeSyncedRecipe(String id) => transaction(() async {
    final recipe = await (select(
      recipes,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    await (delete(recipes)..where((row) => row.id.equals(id))).go();
    if (recipe?.collectionId case final collectionId?) {
      await _refreshSyncedCollectionCount(collectionId);
    }
  });

  Future<void> removeSyncedCollection(String id) =>
      (delete(breadCollections)..where((row) => row.id.equals(id))).go();

  Future<void> clearLocalAccountData() => transaction(() async {
    await delete(userProfiles).go();
    await delete(recipes).go();
    await (delete(
      breadCollections,
    )..where((row) => row.id.isNotValue(allRecipesCollectionId))).go();
    await delete(calculationCache).go();
  });

  Future<void> clearAllLocalData() async {
    await customStatement('PRAGMA secure_delete = ON');
    await transaction(() async {
      await delete(userProfiles).go();
      await delete(recipes).go();
      await delete(breadCollections).go();
      await delete(calculationCache).go();
      await delete(pendingCloudinaryDeletions).go();
    });
    await customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    await customStatement('VACUUM');
  }

  Future<void> detachAccountDataAsGuest() => transaction(() async {
    final now = DateTime.now().toUtc();
    final accountCollections =
        await (select(breadCollections)..where(
              (row) =>
                  row.userId.isNotNull() &
                  row.id.isNotValue(allRecipesCollectionId),
            ))
            .get();
    for (final collection in accountCollections) {
      await (update(
        breadCollections,
      )..where((row) => row.id.equals(collection.id))).write(
        BreadCollectionsCompanion(
          userId: const Value(null),
          syncStatus: Value(
            collection.syncStatus == SyncStatus.pendingDelete.name
                ? collection.syncStatus
                : SyncStatus.pendingCreate.name,
          ),
          updatedAt: Value(
            collection.syncStatus == SyncStatus.pendingDelete.name
                ? collection.updatedAt
                : now,
          ),
        ),
      );
    }
    final accountRecipes = await (select(
      recipes,
    )..where((row) => row.userId.isNotNull())).get();
    for (final recipe in accountRecipes) {
      await (update(recipes)..where((row) => row.id.equals(recipe.id))).write(
        RecipesCompanion(
          userId: const Value(null),
          syncStatus: Value(
            recipe.syncStatus == SyncStatus.pendingDelete.name
                ? recipe.syncStatus
                : SyncStatus.pendingCreate.name,
          ),
          updatedAt: Value(
            recipe.syncStatus == SyncStatus.pendingDelete.name
                ? recipe.updatedAt
                : now,
          ),
        ),
      );
    }
    await (update(userProfiles)..where((row) => row.userId.isNotNull())).write(
      UserProfilesCompanion(
        uid: const Value('guest'),
        userId: const Value(null),
        syncStatus: Value(SyncStatus.pendingCreate.name),
        updatedAt: Value(now),
      ),
    );
  });

  Future<void> saveCollection(BreadCollection collection) {
    if (collection.id == allRecipesCollectionId) {
      throw ArgumentError.value(
        collection.id,
        'collection.id',
        'The all-recipes collection is managed by the application.',
      );
    }
    return into(breadCollections).insertOnConflictUpdate(
      BreadCollectionsCompanion.insert(
        id: collection.id,
        userId: Value(collection.userId),
        name: collection.name,
        recipeCount: Value(collection.recipeCount),
        syncStatus: collection.syncStatus.name,
        createdAt: collection.createdAt,
        updatedAt: collection.updatedAt,
      ),
    );
  }

  Future<void> saveRecipe(Recipe recipe) =>
      transaction(() => _saveRecipeInTransaction(recipe));

  Future<void> saveRecipeAndDeleteCalculation(
    Recipe recipe,
    String calculationId,
  ) => transaction(() async {
    await _saveRecipeInTransaction(recipe);
    await (delete(
      calculationCache,
    )..where((row) => row.id.equals(calculationId))).go();
  });

  Future<BreadCollection> ensureAllRecipesCollection() => transaction(() async {
    final existing = await (select(
      breadCollections,
    )..where((row) => row.id.equals(allRecipesCollectionId))).getSingleOrNull();
    if (existing != null) return _collectionFromRow(existing);

    final collection = BreadCollection(
      id: allRecipesCollectionId,
      name: 'Todas las recetas',
      syncStatus: SyncStatus.pendingCreate,
    );
    await into(breadCollections).insert(
      BreadCollectionsCompanion.insert(
        id: collection.id,
        userId: const Value(null),
        name: collection.name,
        recipeCount: const Value(0),
        syncStatus: collection.syncStatus.name,
        createdAt: collection.createdAt,
        updatedAt: collection.updatedAt,
      ),
    );
    return collection;
  });

  static const allRecipesCollectionId = '00000000-0000-4000-8000-000000000001';

  Future<void> deleteCollection(
    String collectionId, {
    required bool deleteRecipes,
  }) => transaction(() async {
    if (collectionId == allRecipesCollectionId) {
      throw ArgumentError.value(
        collectionId,
        'collectionId',
        'The all-recipes collection cannot be deleted.',
      );
    }
    final collection = await (select(
      breadCollections,
    )..where((row) => row.id.equals(collectionId))).getSingleOrNull();
    if (collection == null) return;

    final now = DateTime.now().toUtc();
    final affectedRecipes =
        await (select(recipes)..where(
              (row) =>
                  row.collectionId.equals(collectionId) &
                  row.syncStatus.isNotValue(SyncStatus.pendingDelete.name),
            ))
            .get();
    if (deleteRecipes) {
      for (final recipe in affectedRecipes) {
        await _enqueueCloudinaryDeletion(recipe.photoPublicId);
      }
      await (update(
        recipes,
      )..where((row) => row.collectionId.equals(collectionId))).write(
        RecipesCompanion(
          syncStatus: Value(SyncStatus.pendingDelete.name),
          updatedAt: Value(now),
        ),
      );
    } else {
      for (final recipe in affectedRecipes) {
        await (update(recipes)..where((row) => row.id.equals(recipe.id))).write(
          RecipesCompanion(
            collectionId: const Value(null),
            syncStatus: Value(
              recipe.syncStatus == SyncStatus.pendingCreate.name
                  ? recipe.syncStatus
                  : SyncStatus.pendingUpdate.name,
            ),
            updatedAt: Value(now),
          ),
        );
      }
    }

    await (update(
      breadCollections,
    )..where((row) => row.id.equals(collectionId))).write(
      BreadCollectionsCompanion(
        recipeCount: const Value(0),
        syncStatus: Value(SyncStatus.pendingDelete.name),
        updatedAt: Value(now),
      ),
    );
  });

  Future<void> deleteRecipe(String recipeId) => transaction(() async {
    final row = await (select(
      recipes,
    )..where((recipe) => recipe.id.equals(recipeId))).getSingleOrNull();
    if (row == null) return;

    await _enqueueCloudinaryDeletion(row.photoPublicId);
    final now = DateTime.now().toUtc();
    await (update(
      recipes,
    )..where((recipe) => recipe.id.equals(recipeId))).write(
      RecipesCompanion(
        syncStatus: Value(SyncStatus.pendingDelete.name),
        updatedAt: Value(now),
      ),
    );
    if (row.collectionId != null) {
      await _updateCollectionCount(row.collectionId!, now);
    }
  });

  Stream<List<PendingCloudinaryDeletion>> watchPendingCloudinaryDeletions() =>
      (select(
        pendingCloudinaryDeletions,
      )..orderBy([(row) => OrderingTerm.asc(row.createdAt)])).watch();

  Future<List<PendingCloudinaryDeletion>> getPendingCloudinaryDeletions() =>
      (select(
        pendingCloudinaryDeletions,
      )..orderBy([(row) => OrderingTerm.asc(row.createdAt)])).get();

  Future<void> completeCloudinaryDeletion(String id) => (delete(
    pendingCloudinaryDeletions,
  )..where((row) => row.id.equals(id))).go();

  Future<void> enqueueCloudinaryDeletion(String publicId) =>
      _enqueueCloudinaryDeletion(publicId);

  Future<void> recordCloudinaryDeletionFailure(String id, String error) async {
    final row = await (select(
      pendingCloudinaryDeletions,
    )..where((entry) => entry.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    await (update(
      pendingCloudinaryDeletions,
    )..where((entry) => entry.id.equals(id))).write(
      PendingCloudinaryDeletionsCompanion(
        attempts: Value(row.attempts + 1),
        lastError: Value(error),
      ),
    );
  }

  Future<void> saveCalculation(CalculationCacheItem item) async {
    await transaction(() async {
      await into(calculationCache).insertOnConflictUpdate(
        CalculationCacheCompanion.insert(
          id: item.id,
          timestamp: item.timestamp,
          mode: item.mode,
          inputSnapshotJson: item.inputSnapshotJson,
          resultSnapshotJson: item.resultSnapshotJson,
        ),
      );
      final rows = await (select(
        calculationCache,
      )..orderBy([(row) => OrderingTerm.desc(row.timestamp)])).get();
      if (rows.length > 15) {
        final expiredIds = rows.skip(15).map((row) => row.id).toList();
        await (delete(
          calculationCache,
        )..where((row) => row.id.isIn(expiredIds))).go();
      }
    });
  }

  Future<CalculationCacheItem?> getCalculationById(String id) async {
    final row = await (select(
      calculationCache,
    )..where((entry) => entry.id.equals(id))).getSingleOrNull();
    return row == null ? null : _cacheItemFromRow(row);
  }

  Future<void> deleteCalculation(String id) async {
    await (delete(calculationCache)..where((row) => row.id.equals(id))).go();
  }

  Future<AppExportDto> exportData() async {
    final profile = await watchProfile().first;
    final collectionRows = await select(breadCollections).get();
    final recipeRows = await select(recipes).get();
    final calculationRows =
        await (select(calculationCache)
              ..orderBy([(row) => OrderingTerm.desc(row.timestamp)])
              ..limit(15))
            .get();
    return AppExportDto(
      profile: profile,
      collections: collectionRows.map(_collectionFromRow).toList(),
      recipes: recipeRows.map(_recipeFromRow).toList(),
      calculations: calculationRows.map(_cacheItemFromRow).toList(),
    );
  }

  Future<AppExportDto> exportPortableData({required String? userId}) async {
    final profile = await getProfileForUser(userId);
    final collectionRows =
        await (select(breadCollections)..where(
              (row) =>
                  row.id.isNotValue(allRecipesCollectionId) &
                  row.syncStatus.isNotValue(SyncStatus.pendingDelete.name),
            ))
            .get();
    final recipeRows =
        await (select(recipes)..where(
              (row) => row.syncStatus.isNotValue(SyncStatus.pendingDelete.name),
            ))
            .get();
    return AppExportDto(
      profile: profile,
      collections: collectionRows.map(_collectionFromRow).toList(),
      recipes: recipeRows.map(_recipeFromRow).toList(),
    );
  }

  Future<bool> hasPortableLibraryData() async {
    final collections =
        await (selectOnly(breadCollections)
              ..addColumns([breadCollections.id.count()])
              ..where(
                breadCollections.id.isNotValue(allRecipesCollectionId) &
                    breadCollections.syncStatus.isNotValue(
                      SyncStatus.pendingDelete.name,
                    ),
              ))
            .map((row) => row.read(breadCollections.id.count()) ?? 0)
            .getSingle();
    if (collections > 0) return true;
    final recipesCount =
        await (selectOnly(recipes)
              ..addColumns([recipes.id.count()])
              ..where(
                recipes.syncStatus.isNotValue(SyncStatus.pendingDelete.name),
              ))
            .map((row) => row.read(recipes.id.count()) ?? 0)
            .getSingle();
    return recipesCount > 0;
  }

  Future<PortableImportResult> importPortableData(
    AppExportDto archive, {
    required bool replaceExisting,
    required String? userId,
    required bool enqueueCloudinaryDeletions,
  }) async {
    if (archive.schemaVersion != 1) {
      throw FormatException(
        'Unsupported schema_version: ${archive.schemaVersion}',
      );
    }

    return transaction(() async {
      if (replaceExisting) {
        final oldRecipes = await select(recipes).get();
        final oldProfiles = await select(userProfiles).get();
        final incomingPublicIds = {
          for (final recipe in archive.recipes)
            if (recipe.photoPublicId != null) recipe.photoPublicId!,
          if (archive.profile?.photoPublicId != null)
            archive.profile!.photoPublicId!,
        };
        if (enqueueCloudinaryDeletions) {
          for (final recipe in oldRecipes) {
            if (!incomingPublicIds.contains(recipe.photoPublicId)) {
              await _enqueueCloudinaryDeletion(recipe.photoPublicId);
            }
          }
          for (final profile in oldProfiles) {
            if (!incomingPublicIds.contains(profile.photoPublicId)) {
              await _enqueueCloudinaryDeletion(profile.photoPublicId);
            }
          }
        }
        await delete(recipes).go();
        await (delete(
          breadCollections,
        )..where((row) => row.id.isNotValue(allRecipesCollectionId))).go();
        await delete(userProfiles).go();
        await (update(
          breadCollections,
        )..where((row) => row.id.equals(allRecipesCollectionId))).write(
          BreadCollectionsCompanion(
            recipeCount: const Value(0),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
      }

      final existingCollectionIds = replaceExisting
          ? <String>{}
          : (await select(breadCollections).get()).map((row) => row.id).toSet();
      final existingRecipeIds = replaceExisting
          ? <String>{}
          : (await select(recipes).get()).map((row) => row.id).toSet();
      final importedCollectionIds = <String>{};
      final importedRecipeIds = <String>{};
      final affectedCollectionIds = <String>{};

      for (final collection in archive.collections) {
        if (collection.id == allRecipesCollectionId) {
          throw const FormatException(
            'El respaldo contiene una colección reservada.',
          );
        }
        if (!existingCollectionIds.add(collection.id)) continue;
        await into(breadCollections).insert(
          BreadCollectionsCompanion.insert(
            id: collection.id,
            userId: Value(userId),
            name: collection.name,
            recipeCount: const Value(0),
            syncStatus: userId == null
                ? SyncStatus.synced.name
                : SyncStatus.pendingCreate.name,
            createdAt: collection.createdAt,
            updatedAt: collection.updatedAt,
          ),
        );
        importedCollectionIds.add(collection.id);
      }

      for (final recipe in archive.recipes) {
        if (!existingRecipeIds.add(recipe.id)) continue;
        await _insertRecipe(
          Recipe(
            id: recipe.id,
            userId: userId,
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
            localPhotoPath: recipe.localPhotoPath,
            localPhotoThumbnailPath: recipe.localPhotoThumbnailPath,
            syncStatus: userId == null
                ? SyncStatus.synced
                : SyncStatus.pendingCreate,
            createdAt: recipe.createdAt,
            updatedAt: recipe.updatedAt,
          ),
        );
        importedRecipeIds.add(recipe.id);
        if (recipe.collectionId != null) {
          affectedCollectionIds.add(recipe.collectionId!);
        }
      }

      var importedProfile = false;
      final profileRows =
          await (select(userProfiles)..where(
                (row) => userId == null
                    ? row.userId.isNull()
                    : row.userId.equals(userId),
              ))
              .get();
      if (archive.profile != null && (replaceExisting || profileRows.isEmpty)) {
        final profile = archive.profile!;
        final conflictingId = await (select(
          userProfiles,
        )..where((row) => row.id.equals(profile.id))).getSingleOrNull();
        await into(userProfiles).insert(
          UserProfilesCompanion.insert(
            id: conflictingId == null ? profile.id : const Uuid().v4(),
            uid: userId ?? 'guest',
            userId: Value(userId),
            fullName: profile.fullName,
            phone: profile.phone,
            bakeryName: Value(profile.bakeryName),
            photoUrl: Value(profile.photoUrl),
            photoPublicId: Value(profile.photoPublicId),
            localPhotoPath: Value(profile.localPhotoPath),
            localPhotoThumbnailPath: Value(profile.localPhotoThumbnailPath),
            syncStatus: userId == null
                ? SyncStatus.synced.name
                : SyncStatus.pendingCreate.name,
            createdAt: profile.createdAt,
            updatedAt: profile.updatedAt,
          ),
        );
        importedProfile = true;
      }

      affectedCollectionIds.addAll(importedCollectionIds);
      for (final collectionId in affectedCollectionIds) {
        await _refreshSyncedCollectionCount(collectionId);
      }
      return PortableImportResult(
        importedCollectionIds: importedCollectionIds,
        importedRecipeIds: importedRecipeIds,
        profileImported: importedProfile,
      );
    });
  }

  Future<void> importData(AppExportDto archive) async {
    if (archive.schemaVersion != 1) {
      throw FormatException(
        'Unsupported schema_version: ${archive.schemaVersion}',
      );
    }

    await transaction(() async {
      final profile = archive.profile;
      if (profile != null) {
        await into(userProfiles).insertOnConflictUpdate(
          UserProfilesCompanion.insert(
            id: profile.id,
            uid: profile.uid,
            userId: Value(profile.userId),
            fullName: profile.fullName,
            phone: profile.phone,
            bakeryName: Value(profile.bakeryName),
            photoUrl: Value(profile.photoUrl),
            photoPublicId: Value(profile.photoPublicId),
            localPhotoPath: Value(profile.localPhotoPath),
            localPhotoThumbnailPath: Value(profile.localPhotoThumbnailPath),
            syncStatus: profile.syncStatus.name,
            createdAt: profile.createdAt,
            updatedAt: profile.updatedAt,
          ),
        );
      }

      for (final collection in archive.collections) {
        await into(breadCollections).insertOnConflictUpdate(
          BreadCollectionsCompanion.insert(
            id: collection.id,
            userId: Value(collection.userId),
            name: collection.name,
            recipeCount: Value(collection.recipeCount),
            syncStatus: collection.syncStatus.name,
            createdAt: collection.createdAt,
            updatedAt: collection.updatedAt,
          ),
        );
      }

      for (final recipe in archive.recipes) {
        await _insertRecipe(recipe);
      }

      for (final item in archive.calculations) {
        await into(calculationCache).insertOnConflictUpdate(
          CalculationCacheCompanion.insert(
            id: item.id,
            timestamp: item.timestamp,
            mode: item.mode,
            inputSnapshotJson: item.inputSnapshotJson,
            resultSnapshotJson: item.resultSnapshotJson,
          ),
        );
      }

      final rows = await (select(
        calculationCache,
      )..orderBy([(row) => OrderingTerm.desc(row.timestamp)])).get();
      if (rows.length > 15) {
        final expiredIds = rows.skip(15).map((row) => row.id).toList();
        await (delete(
          calculationCache,
        )..where((row) => row.id.isIn(expiredIds))).go();
      }
    });
  }

  Future<void> _insertRecipe(Recipe recipe) =>
      into(recipes).insertOnConflictUpdate(
        RecipesCompanion.insert(
          id: recipe.id,
          userId: Value(recipe.userId),
          collectionId: Value(recipe.collectionId),
          title: recipe.title,
          notes: Value(recipe.notes),
          mode: recipe.mode.name,
          ingredientsList: jsonEncode(
            recipe.ingredientsList.map((item) => item.toJson()).toList(),
          ),
          prefermentData: Value(
            recipe.prefermentData == null
                ? null
                : jsonEncode(recipe.prefermentData!.toJson()),
          ),
          yieldConfig: jsonEncode(recipe.yieldConfig.toJson()),
          portioningConfig: Value(
            recipe.portioningConfig == null
                ? null
                : jsonEncode(recipe.portioningConfig!.toJson()),
          ),
          summaryRows: Value(
            recipe.summaryRows == null
                ? null
                : jsonEncode(
                    recipe.summaryRows!.map((row) => row.toJson()).toList(),
                  ),
          ),
          summaryMode: Value(recipe.summaryMode?.name),
          scaleFactor: Value(recipe.scaleFactor),
          hydrationPercent: Value(recipe.hydrationPercent),
          hydrationDiagnostic: Value(recipe.hydrationDiagnostic?.name),
          bakedMassGrams: Value(recipe.bakedMassGrams),
          totalMassGrams: recipe.totalMassGrams,
          latitude: Value(recipe.latitude),
          longitude: Value(recipe.longitude),
          locationName: Value(recipe.locationName),
          photoUrl: Value(recipe.photoUrl),
          photoPublicId: Value(recipe.photoPublicId),
          localPhotoPath: Value(recipe.localPhotoPath),
          localPhotoThumbnailPath: Value(recipe.localPhotoThumbnailPath),
          syncStatus: recipe.syncStatus.name,
          createdAt: recipe.createdAt,
          updatedAt: recipe.updatedAt,
        ),
      );

  Future<void> _saveRecipeInTransaction(Recipe recipe) async {
    final previous = await (select(
      recipes,
    )..where((row) => row.id.equals(recipe.id))).getSingleOrNull();
    if (previous != null && previous.photoPublicId != recipe.photoPublicId) {
      await _enqueueCloudinaryDeletion(previous.photoPublicId);
    }
    await _insertRecipe(recipe);

    final now = DateTime.now().toUtc();
    final affectedCollections = <String>{
      if (previous?.collectionId != null) previous!.collectionId!,
      if (recipe.collectionId != null) recipe.collectionId!,
    };
    for (final collectionId in affectedCollections) {
      await _updateCollectionCount(collectionId, now);
    }
  }

  Future<void> _updateCollectionCount(String collectionId, DateTime now) async {
    final collection = await (select(
      breadCollections,
    )..where((row) => row.id.equals(collectionId))).getSingleOrNull();
    if (collection == null) return;
    final countExpression = recipes.id.count();
    final count =
        await (selectOnly(recipes)
              ..addColumns([countExpression])
              ..where(
                recipes.collectionId.equals(collectionId) &
                    recipes.syncStatus.isNotValue(
                      SyncStatus.pendingDelete.name,
                    ),
              ))
            .map((row) => row.read(countExpression) ?? 0)
            .getSingle();
    await (update(
      breadCollections,
    )..where((row) => row.id.equals(collectionId))).write(
      BreadCollectionsCompanion(
        recipeCount: Value(count),
        updatedAt: Value(now),
        syncStatus: Value(
          collection.syncStatus == SyncStatus.pendingCreate.name
              ? collection.syncStatus
              : SyncStatus.pendingUpdate.name,
        ),
      ),
    );
  }

  Future<void> _refreshSyncedCollectionCount(String collectionId) async {
    final countExpression = recipes.id.count();
    final count =
        await (selectOnly(recipes)
              ..addColumns([countExpression])
              ..where(
                recipes.collectionId.equals(collectionId) &
                    recipes.syncStatus.isNotValue(
                      SyncStatus.pendingDelete.name,
                    ),
              ))
            .map((row) => row.read(countExpression) ?? 0)
            .getSingle();
    await (update(breadCollections)
          ..where((row) => row.id.equals(collectionId)))
        .write(BreadCollectionsCompanion(recipeCount: Value(count)));
  }

  Future<void> _enqueueCloudinaryDeletion(String? publicId) async {
    if (publicId == null || publicId.isEmpty) return;
    await into(pendingCloudinaryDeletions).insert(
      PendingCloudinaryDeletionsCompanion.insert(
        id: const Uuid().v4(),
        publicId: publicId,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> markCollectionDeleted(String id) async {
    await (update(breadCollections)..where((row) => row.id.equals(id))).write(
      BreadCollectionsCompanion(
        syncStatus: Value(SyncStatus.pendingDelete.name),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  UserProfile _profileFromRow(UserProfileRow row) => UserProfile(
    id: row.id,
    uid: row.uid,
    userId: row.userId,
    fullName: row.fullName,
    phone: row.phone,
    bakeryName: row.bakeryName,
    photoUrl: row.photoUrl,
    photoPublicId: row.photoPublicId,
    localPhotoPath: row.localPhotoPath,
    localPhotoThumbnailPath: row.localPhotoThumbnailPath,
    syncStatus: SyncStatus.values.byName(row.syncStatus),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );

  BreadCollection _collectionFromRow(BreadCollectionRow row) => BreadCollection(
    id: row.id,
    userId: row.userId,
    name: row.name,
    recipeCount: row.recipeCount,
    syncStatus: SyncStatus.values.byName(row.syncStatus),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );

  Recipe _recipeFromRow(RecipeRow row) => Recipe(
    id: row.id,
    userId: row.userId,
    collectionId: row.collectionId,
    title: row.title,
    notes: row.notes,
    mode: RecipeMode.values.byName(row.mode),
    ingredientsList: (jsonDecode(row.ingredientsList) as List<Object?>)
        .map(
          (item) => RecipeIngredient.fromJson(
            Map<String, Object?>.from(item! as Map),
          ),
        )
        .toList(),
    prefermentData: row.prefermentData == null
        ? null
        : PrefermentData.fromJson(
            Map<String, Object?>.from(jsonDecode(row.prefermentData!) as Map),
          ),
    yieldConfig: YieldConfig.fromJson(
      Map<String, Object?>.from(jsonDecode(row.yieldConfig) as Map),
    ),
    portioningConfig: row.portioningConfig == null
        ? null
        : YieldConfig.fromJson(
            Map<String, Object?>.from(jsonDecode(row.portioningConfig!) as Map),
          ),
    summaryRows: row.summaryRows == null
        ? null
        : (jsonDecode(row.summaryRows!) as List<Object?>)
              .map(
                (item) => RecipeSummaryRow.fromJson(
                  Map<String, Object?>.from(item! as Map),
                ),
              )
              .toList(growable: false),
    summaryMode: row.summaryMode == null
        ? null
        : RecipeSummaryMode.values.byName(row.summaryMode!),
    scaleFactor: row.scaleFactor,
    hydrationPercent: row.hydrationPercent,
    hydrationDiagnostic: row.hydrationDiagnostic == null
        ? null
        : HydrationDiagnostic.values.byName(row.hydrationDiagnostic!),
    bakedMassGrams: row.bakedMassGrams,
    totalMassGrams: row.totalMassGrams,
    latitude: row.latitude,
    longitude: row.longitude,
    locationName: row.locationName,
    photoUrl: row.photoUrl,
    photoPublicId: row.photoPublicId,
    localPhotoPath: row.localPhotoPath,
    localPhotoThumbnailPath: row.localPhotoThumbnailPath,
    syncStatus: SyncStatus.values.byName(row.syncStatus),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );

  CalculationCacheItem _cacheItemFromRow(CalculationCacheData row) =>
      CalculationCacheItem(
        id: row.id,
        timestamp: row.timestamp,
        mode: row.mode,
        inputSnapshotJson: row.inputSnapshotJson,
        resultSnapshotJson: row.resultSnapshotJson,
      );
}
