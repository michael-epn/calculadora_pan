import 'package:uuid/uuid.dart';

import '../../../core/database/sync_status.dart';

class UserProfile {
  UserProfile({
    String? id,
    required this.uid,
    this.userId,
    required this.fullName,
    required this.phone,
    this.bakeryName,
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
  final String uid;
  final String? userId;
  final String fullName;
  final String phone;
  final String? bakeryName;
  final String? photoUrl;
  final String? photoPublicId;
  final String? localPhotoPath;
  final String? localPhotoThumbnailPath;
  final SyncStatus syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'uid': uid,
    'userId': userId,
    'fullName': fullName,
    'phone': phone,
    'bakeryName': bakeryName,
    'photoUrl': photoUrl,
    'photoPublicId': photoPublicId,
    'localPhotoPath': localPhotoPath,
    'localPhotoThumbnailPath': localPhotoThumbnailPath,
    'syncStatus': syncStatus.name,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory UserProfile.fromJson(Map<String, Object?> json) => UserProfile(
    id: json['id']! as String,
    uid: json['uid']! as String,
    userId: json['userId'] as String?,
    fullName: json['fullName']! as String,
    phone: json['phone']! as String,
    bakeryName: json['bakeryName'] as String?,
    photoUrl: json['photoUrl'] as String?,
    photoPublicId: json['photoPublicId'] as String?,
    localPhotoPath: json['localPhotoPath'] as String?,
    localPhotoThumbnailPath: json['localPhotoThumbnailPath'] as String?,
    syncStatus: SyncStatus.values.byName(json['syncStatus']! as String),
    createdAt: DateTime.parse(json['createdAt']! as String),
    updatedAt: DateTime.parse(json['updatedAt']! as String),
  );
}
