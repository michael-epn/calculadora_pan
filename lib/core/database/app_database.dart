import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import '../data/export_dto.dart';
import '../../features/account/domain/user_profile.dart';
import '../../features/calculator/domain/calculation_cache_item.dart';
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
class Recipes extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text().nullable()();
  TextColumn get collectionId => text()();
  TextColumn get title => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get mode => text()();
  TextColumn get ingredientsList => text()();
  TextColumn get prefermentData => text().nullable()();
  TextColumn get yieldConfig => text()();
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

@DriftDatabase(
  tables: [UserProfiles, BreadCollections, Recipes, CalculationCache],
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
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(recipes, recipes.localPhotoThumbnailPath);
      }
    },
  );

  Stream<UserProfile?> watchProfile() =>
      (select(userProfiles)
            ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)])
            ..limit(1))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _profileFromRow(row));

  Stream<List<BreadCollection>> watchCollections() =>
      (select(breadCollections)
            ..where(
              (row) => row.syncStatus.isNotValue(SyncStatus.pendingDelete.name),
            )
            ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
          .watch()
          .map((rows) => rows.map(_collectionFromRow).toList());

  Stream<List<Recipe>> watchRecipes(String collectionId) =>
      (select(recipes)
            ..where(
              (row) =>
                  row.collectionId.equals(collectionId) &
                  row.syncStatus.isNotValue(SyncStatus.pendingDelete.name),
            )
            ..orderBy([(row) => OrderingTerm.desc(row.updatedAt)]))
          .watch()
          .map((rows) => rows.map(_recipeFromRow).toList());

  Stream<Recipe?> watchRecipe(String id) =>
      (select(recipes)..where((row) => row.id.equals(id)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _recipeFromRow(row));

  Stream<List<CalculationCacheItem>> watchRecentCalculations() =>
      (select(calculationCache)
            ..orderBy([(row) => OrderingTerm.desc(row.timestamp)])
            ..limit(15))
          .watch()
          .map((rows) => rows.map(_cacheItemFromRow).toList());

  Future<void> saveProfile(UserProfile profile) async {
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
        syncStatus: profile.syncStatus.name,
        createdAt: profile.createdAt,
        updatedAt: profile.updatedAt,
      ),
    );
  }

  Future<void> saveCollection(BreadCollection collection) =>
      into(breadCollections).insertOnConflictUpdate(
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
          collectionId: recipe.collectionId,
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
    await _insertRecipe(recipe);

    final collection = await (select(
      breadCollections,
    )..where((row) => row.id.equals(recipe.collectionId))).getSingleOrNull();
    if (collection == null) return;

    final savedRecipes =
        await (select(recipes)..where(
              (row) =>
                  row.collectionId.equals(recipe.collectionId) &
                  row.syncStatus.isNotValue(SyncStatus.pendingDelete.name),
            ))
            .get();
    await (update(
      breadCollections,
    )..where((row) => row.id.equals(recipe.collectionId))).write(
      BreadCollectionsCompanion(
        recipeCount: Value(savedRecipes.length),
        updatedAt: Value(DateTime.now().toUtc()),
        syncStatus: Value(
          collection.syncStatus == SyncStatus.pendingCreate.name
              ? collection.syncStatus
              : SyncStatus.pendingUpdate.name,
        ),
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
