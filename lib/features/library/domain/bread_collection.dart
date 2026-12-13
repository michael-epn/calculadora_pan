import 'package:uuid/uuid.dart';

import '../../../core/database/sync_status.dart';

class BreadCollection {
  BreadCollection({
    String? id,
    this.userId,
    required this.name,
    this.recipeCount = 0,
    this.syncStatus = SyncStatus.pendingCreate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now().toUtc(),
       updatedAt = updatedAt ?? DateTime.now().toUtc();

  final String id;
  final String? userId;
  final String name;
  final int recipeCount;
  final SyncStatus syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'userId': userId,
    'name': name,
    'recipeCount': recipeCount,
    'syncStatus': syncStatus.name,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory BreadCollection.fromJson(Map<String, Object?> json) =>
      BreadCollection(
        id: json['id']! as String,
        userId: json['userId'] as String?,
        name: json['name']! as String,
        recipeCount: json['recipeCount']! as int,
        syncStatus: SyncStatus.values.byName(json['syncStatus']! as String),
        createdAt: DateTime.parse(json['createdAt']! as String),
        updatedAt: DateTime.parse(json['updatedAt']! as String),
      );
}
