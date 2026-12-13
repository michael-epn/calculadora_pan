import 'dart:convert';

import '../../features/account/domain/user_profile.dart';
import '../../features/calculator/domain/calculation_cache_item.dart';
import '../../features/library/domain/bread_collection.dart';
import '../../features/library/domain/recipe.dart';

class AppExportDto {
  const AppExportDto({
    this.schemaVersion = 1,
    this.profile,
    this.collections = const [],
    this.recipes = const [],
    this.calculations = const [],
  });

  final int schemaVersion;
  final UserProfile? profile;
  final List<BreadCollection> collections;
  final List<Recipe> recipes;
  final List<CalculationCacheItem> calculations;

  Map<String, Object?> toJson() => {
    'schema_version': schemaVersion,
    'profile': profile?.toJson(),
    'collections': collections.map((item) => item.toJson()).toList(),
    'recipes': recipes.map((item) => item.toJson()).toList(),
    'calculations': calculations.map((item) => item.toJson()).toList(),
  };

  String encode() => jsonEncode(toJson());

  factory AppExportDto.fromJson(Map<String, Object?> json) {
    final version = json['schema_version']! as int;
    if (version != 1) {
      throw FormatException('Unsupported schema_version: $version');
    }

    return AppExportDto(
      schemaVersion: version,
      profile: json['profile'] == null
          ? null
          : UserProfile.fromJson(
              Map<String, Object?>.from(json['profile']! as Map),
            ),
      collections: _decodeList(json['collections'], BreadCollection.fromJson),
      recipes: _decodeList(json['recipes'], Recipe.fromJson),
      calculations: _decodeList(
        json['calculations'],
        CalculationCacheItem.fromJson,
      ),
    );
  }

  factory AppExportDto.decode(String source) => AppExportDto.fromJson(
    Map<String, Object?>.from(jsonDecode(source) as Map),
  );
}

List<T> _decodeList<T>(Object? value, T Function(Map<String, Object?>) decode) {
  if (value == null) return const [];
  return (value as List<Object?>)
      .map((item) => decode(Map<String, Object?>.from(item! as Map)))
      .toList();
}
