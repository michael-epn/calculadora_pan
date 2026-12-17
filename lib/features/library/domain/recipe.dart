import 'package:uuid/uuid.dart';

import '../../../core/database/sync_status.dart';
import '../../calculator/domain/calculator_engine.dart';

enum RecipeMode { fromScratch, existingRecipe }

enum YieldType { byUnit, byWeight }

enum RecipeSummaryMode { creation, existing }

class RecipeIngredient {
  const RecipeIngredient({
    required this.name,
    required this.grams,
    this.originalAmount,
    this.originalUnit,
  });

  final String name;
  final double grams;
  final double? originalAmount;
  final String? originalUnit;

  Map<String, Object?> toJson() => {
    'name': name,
    'grams': grams,
    'originalAmount': originalAmount,
    'originalUnit': originalUnit,
  };

  factory RecipeIngredient.fromJson(Map<String, Object?> json) =>
      RecipeIngredient(
        name: json['name']! as String,
        grams: (json['grams']! as num).toDouble(),
        originalAmount: (json['originalAmount'] as num?)?.toDouble(),
        originalUnit: json['originalUnit'] as String?,
      );
}

class PrefermentData {
  const PrefermentData({
    required this.name,
    required this.hydrationPercent,
    required this.ingredientsList,
  });

  final String name;
  final double hydrationPercent;
  final List<RecipeIngredient> ingredientsList;

  Map<String, Object?> toJson() => {
    'name': name,
    'hydrationPercent': hydrationPercent,
    'ingredientsList': ingredientsList.map((item) => item.toJson()).toList(),
  };

  factory PrefermentData.fromJson(Map<String, Object?> json) => PrefermentData(
    name: json['name']! as String,
    hydrationPercent: (json['hydrationPercent']! as num).toDouble(),
    ingredientsList: (json['ingredientsList']! as List<Object?>)
        .map(
          (item) => RecipeIngredient.fromJson(
            Map<String, Object?>.from(item! as Map),
          ),
        )
        .toList(),
  );
}

class YieldConfig {
  const YieldConfig({
    required this.type,
    required this.targetValue,
    required this.unit,
  });

  final YieldType type;
  final double targetValue;
  final String unit;

  Map<String, Object?> toJson() => {
    'type': type.name,
    'targetValue': targetValue,
    'unit': unit,
  };

  factory YieldConfig.fromJson(Map<String, Object?> json) => YieldConfig(
    type: YieldType.values.byName(json['type']! as String),
    targetValue: (json['targetValue']! as num).toDouble(),
    unit: json['unit']! as String,
  );
}

class Recipe {
  Recipe({
    String? id,
    this.userId,
    this.collectionId,
    required this.title,
    this.notes,
    required this.mode,
    required this.ingredientsList,
    this.prefermentData,
    required this.yieldConfig,
    this.portioningConfig,
    this.summaryRows,
    this.summaryMode,
    this.scaleFactor = 1,
    this.hydrationPercent,
    this.hydrationDiagnostic,
    this.bakedMassGrams,
    required this.totalMassGrams,
    this.latitude,
    this.longitude,
    this.locationName,
    this.photoUrl,
    this.photoPublicId,
    this.localPhotoPath,
    this.localPhotoThumbnailPath,
    this.syncStatus = SyncStatus.pendingCreate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now().toUtc(),
       updatedAt = updatedAt ?? DateTime.now().toUtc();

  final String id;
  final String? userId;
  final String? collectionId;
  final String title;
  final String? notes;
  final RecipeMode mode;
  final List<RecipeIngredient> ingredientsList;
  final PrefermentData? prefermentData;
  final YieldConfig yieldConfig;
  final YieldConfig? portioningConfig;
  final List<RecipeSummaryRow>? summaryRows;
  final RecipeSummaryMode? summaryMode;
  final double scaleFactor;
  final double? hydrationPercent;
  final HydrationDiagnostic? hydrationDiagnostic;
  final double? bakedMassGrams;
  final double totalMassGrams;
  final double? latitude;
  final double? longitude;
  final String? locationName;
  final String? photoUrl;
  final String? photoPublicId;
  final String? localPhotoPath;
  final String? localPhotoThumbnailPath;
  final SyncStatus syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'userId': userId,
    'collectionId': collectionId,
    'title': title,
    'notes': notes,
    'mode': mode.name,
    'ingredientsList': ingredientsList.map((item) => item.toJson()).toList(),
    'prefermentData': prefermentData?.toJson(),
    'yieldConfig': yieldConfig.toJson(),
    'portioningConfig': portioningConfig?.toJson(),
    'summaryRows': summaryRows?.map((row) => row.toJson()).toList(),
    'summaryMode': summaryMode?.name,
    'scaleFactor': scaleFactor,
    'hydrationPercent': hydrationPercent,
    'hydrationDiagnostic': hydrationDiagnostic?.name,
    'bakedMassGrams': bakedMassGrams,
    'totalMassGrams': totalMassGrams,
    'latitude': latitude,
    'longitude': longitude,
    'locationName': locationName,
    'photoUrl': photoUrl,
    'photoPublicId': photoPublicId,
    'localPhotoPath': localPhotoPath,
    'localPhotoThumbnailPath': localPhotoThumbnailPath,
    'syncStatus': syncStatus.name,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Recipe.fromJson(Map<String, Object?> json) => Recipe(
    id: json['id']! as String,
    userId: json['userId'] as String?,
    collectionId: json['collectionId'] as String?,
    title: json['title']! as String,
    notes: json['notes'] as String?,
    mode: RecipeMode.values.byName(json['mode']! as String),
    ingredientsList: (json['ingredientsList']! as List<Object?>)
        .map(
          (item) => RecipeIngredient.fromJson(
            Map<String, Object?>.from(item! as Map),
          ),
        )
        .toList(),
    prefermentData: json['prefermentData'] == null
        ? null
        : PrefermentData.fromJson(
            Map<String, Object?>.from(json['prefermentData']! as Map),
          ),
    yieldConfig: YieldConfig.fromJson(
      Map<String, Object?>.from(json['yieldConfig']! as Map),
    ),
    portioningConfig: json['portioningConfig'] == null
        ? null
        : YieldConfig.fromJson(
            Map<String, Object?>.from(json['portioningConfig']! as Map),
          ),
    summaryRows: json['summaryRows'] == null
        ? null
        : (json['summaryRows']! as List<Object?>)
              .map(
                (item) => RecipeSummaryRow.fromJson(
                  Map<String, Object?>.from(item! as Map),
                ),
              )
              .toList(growable: false),
    summaryMode: json['summaryMode'] == null
        ? null
        : RecipeSummaryMode.values.byName(json['summaryMode']! as String),
    scaleFactor: (json['scaleFactor'] as num?)?.toDouble() ?? 1,
    hydrationPercent: (json['hydrationPercent'] as num?)?.toDouble(),
    hydrationDiagnostic: json['hydrationDiagnostic'] == null
        ? null
        : HydrationDiagnostic.values.byName(
            json['hydrationDiagnostic']! as String,
          ),
    bakedMassGrams: (json['bakedMassGrams'] as num?)?.toDouble(),
    totalMassGrams: (json['totalMassGrams']! as num).toDouble(),
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    locationName: json['locationName'] as String?,
    photoUrl: json['photoUrl'] as String?,
    photoPublicId: json['photoPublicId'] as String?,
    localPhotoPath: json['localPhotoPath'] as String?,
    localPhotoThumbnailPath: json['localPhotoThumbnailPath'] as String?,
    syncStatus: SyncStatus.values.byName(json['syncStatus']! as String),
    createdAt: DateTime.parse(json['createdAt']! as String),
    updatedAt: DateTime.parse(json['updatedAt']! as String),
  );
}
