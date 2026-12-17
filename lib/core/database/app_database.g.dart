// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bakeryNameMeta = const VerificationMeta(
    'bakeryName',
  );
  @override
  late final GeneratedColumn<String> bakeryName = GeneratedColumn<String>(
    'bakery_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoUrlMeta = const VerificationMeta(
    'photoUrl',
  );
  @override
  late final GeneratedColumn<String> photoUrl = GeneratedColumn<String>(
    'photo_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPublicIdMeta = const VerificationMeta(
    'photoPublicId',
  );
  @override
  late final GeneratedColumn<String> photoPublicId = GeneratedColumn<String>(
    'photo_public_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localPhotoPathMeta = const VerificationMeta(
    'localPhotoPath',
  );
  @override
  late final GeneratedColumn<String> localPhotoPath = GeneratedColumn<String>(
    'local_photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localPhotoThumbnailPathMeta =
      const VerificationMeta('localPhotoThumbnailPath');
  @override
  late final GeneratedColumn<String> localPhotoThumbnailPath =
      GeneratedColumn<String>(
        'local_photo_thumbnail_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uid,
    userId,
    fullName,
    phone,
    bakeryName,
    photoUrl,
    photoPublicId,
    localPhotoPath,
    localPhotoThumbnailPath,
    syncStatus,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneMeta);
    }
    if (data.containsKey('bakery_name')) {
      context.handle(
        _bakeryNameMeta,
        bakeryName.isAcceptableOrUnknown(data['bakery_name']!, _bakeryNameMeta),
      );
    }
    if (data.containsKey('photo_url')) {
      context.handle(
        _photoUrlMeta,
        photoUrl.isAcceptableOrUnknown(data['photo_url']!, _photoUrlMeta),
      );
    }
    if (data.containsKey('photo_public_id')) {
      context.handle(
        _photoPublicIdMeta,
        photoPublicId.isAcceptableOrUnknown(
          data['photo_public_id']!,
          _photoPublicIdMeta,
        ),
      );
    }
    if (data.containsKey('local_photo_path')) {
      context.handle(
        _localPhotoPathMeta,
        localPhotoPath.isAcceptableOrUnknown(
          data['local_photo_path']!,
          _localPhotoPathMeta,
        ),
      );
    }
    if (data.containsKey('local_photo_thumbnail_path')) {
      context.handle(
        _localPhotoThumbnailPathMeta,
        localPhotoThumbnailPath.isAcceptableOrUnknown(
          data['local_photo_thumbnail_path']!,
          _localPhotoThumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    } else if (isInserting) {
      context.missing(_syncStatusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      )!,
      bakeryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bakery_name'],
      ),
      photoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_url'],
      ),
      photoPublicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_public_id'],
      ),
      localPhotoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_photo_path'],
      ),
      localPhotoThumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_photo_thumbnail_path'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfileRow extends DataClass implements Insertable<UserProfileRow> {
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
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  const UserProfileRow({
    required this.id,
    required this.uid,
    this.userId,
    required this.fullName,
    required this.phone,
    this.bakeryName,
    this.photoUrl,
    this.photoPublicId,
    this.localPhotoPath,
    this.localPhotoThumbnailPath,
    required this.syncStatus,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['uid'] = Variable<String>(uid);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['full_name'] = Variable<String>(fullName);
    map['phone'] = Variable<String>(phone);
    if (!nullToAbsent || bakeryName != null) {
      map['bakery_name'] = Variable<String>(bakeryName);
    }
    if (!nullToAbsent || photoUrl != null) {
      map['photo_url'] = Variable<String>(photoUrl);
    }
    if (!nullToAbsent || photoPublicId != null) {
      map['photo_public_id'] = Variable<String>(photoPublicId);
    }
    if (!nullToAbsent || localPhotoPath != null) {
      map['local_photo_path'] = Variable<String>(localPhotoPath);
    }
    if (!nullToAbsent || localPhotoThumbnailPath != null) {
      map['local_photo_thumbnail_path'] = Variable<String>(
        localPhotoThumbnailPath,
      );
    }
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      uid: Value(uid),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      fullName: Value(fullName),
      phone: Value(phone),
      bakeryName: bakeryName == null && nullToAbsent
          ? const Value.absent()
          : Value(bakeryName),
      photoUrl: photoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUrl),
      photoPublicId: photoPublicId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPublicId),
      localPhotoPath: localPhotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPhotoPath),
      localPhotoThumbnailPath: localPhotoThumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPhotoThumbnailPath),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileRow(
      id: serializer.fromJson<String>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      userId: serializer.fromJson<String?>(json['userId']),
      fullName: serializer.fromJson<String>(json['fullName']),
      phone: serializer.fromJson<String>(json['phone']),
      bakeryName: serializer.fromJson<String?>(json['bakeryName']),
      photoUrl: serializer.fromJson<String?>(json['photoUrl']),
      photoPublicId: serializer.fromJson<String?>(json['photoPublicId']),
      localPhotoPath: serializer.fromJson<String?>(json['localPhotoPath']),
      localPhotoThumbnailPath: serializer.fromJson<String?>(
        json['localPhotoThumbnailPath'],
      ),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'uid': serializer.toJson<String>(uid),
      'userId': serializer.toJson<String?>(userId),
      'fullName': serializer.toJson<String>(fullName),
      'phone': serializer.toJson<String>(phone),
      'bakeryName': serializer.toJson<String?>(bakeryName),
      'photoUrl': serializer.toJson<String?>(photoUrl),
      'photoPublicId': serializer.toJson<String?>(photoPublicId),
      'localPhotoPath': serializer.toJson<String?>(localPhotoPath),
      'localPhotoThumbnailPath': serializer.toJson<String?>(
        localPhotoThumbnailPath,
      ),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserProfileRow copyWith({
    String? id,
    String? uid,
    Value<String?> userId = const Value.absent(),
    String? fullName,
    String? phone,
    Value<String?> bakeryName = const Value.absent(),
    Value<String?> photoUrl = const Value.absent(),
    Value<String?> photoPublicId = const Value.absent(),
    Value<String?> localPhotoPath = const Value.absent(),
    Value<String?> localPhotoThumbnailPath = const Value.absent(),
    String? syncStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => UserProfileRow(
    id: id ?? this.id,
    uid: uid ?? this.uid,
    userId: userId.present ? userId.value : this.userId,
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    bakeryName: bakeryName.present ? bakeryName.value : this.bakeryName,
    photoUrl: photoUrl.present ? photoUrl.value : this.photoUrl,
    photoPublicId: photoPublicId.present
        ? photoPublicId.value
        : this.photoPublicId,
    localPhotoPath: localPhotoPath.present
        ? localPhotoPath.value
        : this.localPhotoPath,
    localPhotoThumbnailPath: localPhotoThumbnailPath.present
        ? localPhotoThumbnailPath.value
        : this.localPhotoThumbnailPath,
    syncStatus: syncStatus ?? this.syncStatus,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserProfileRow copyWithCompanion(UserProfilesCompanion data) {
    return UserProfileRow(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      userId: data.userId.present ? data.userId.value : this.userId,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      phone: data.phone.present ? data.phone.value : this.phone,
      bakeryName: data.bakeryName.present
          ? data.bakeryName.value
          : this.bakeryName,
      photoUrl: data.photoUrl.present ? data.photoUrl.value : this.photoUrl,
      photoPublicId: data.photoPublicId.present
          ? data.photoPublicId.value
          : this.photoPublicId,
      localPhotoPath: data.localPhotoPath.present
          ? data.localPhotoPath.value
          : this.localPhotoPath,
      localPhotoThumbnailPath: data.localPhotoThumbnailPath.present
          ? data.localPhotoThumbnailPath.value
          : this.localPhotoThumbnailPath,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileRow(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('userId: $userId, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('bakeryName: $bakeryName, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('photoPublicId: $photoPublicId, ')
          ..write('localPhotoPath: $localPhotoPath, ')
          ..write('localPhotoThumbnailPath: $localPhotoThumbnailPath, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uid,
    userId,
    fullName,
    phone,
    bakeryName,
    photoUrl,
    photoPublicId,
    localPhotoPath,
    localPhotoThumbnailPath,
    syncStatus,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileRow &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.userId == this.userId &&
          other.fullName == this.fullName &&
          other.phone == this.phone &&
          other.bakeryName == this.bakeryName &&
          other.photoUrl == this.photoUrl &&
          other.photoPublicId == this.photoPublicId &&
          other.localPhotoPath == this.localPhotoPath &&
          other.localPhotoThumbnailPath == this.localPhotoThumbnailPath &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfileRow> {
  final Value<String> id;
  final Value<String> uid;
  final Value<String?> userId;
  final Value<String> fullName;
  final Value<String> phone;
  final Value<String?> bakeryName;
  final Value<String?> photoUrl;
  final Value<String?> photoPublicId;
  final Value<String?> localPhotoPath;
  final Value<String?> localPhotoThumbnailPath;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.userId = const Value.absent(),
    this.fullName = const Value.absent(),
    this.phone = const Value.absent(),
    this.bakeryName = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.photoPublicId = const Value.absent(),
    this.localPhotoPath = const Value.absent(),
    this.localPhotoThumbnailPath = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    required String id,
    required String uid,
    this.userId = const Value.absent(),
    required String fullName,
    required String phone,
    this.bakeryName = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.photoPublicId = const Value.absent(),
    this.localPhotoPath = const Value.absent(),
    this.localPhotoThumbnailPath = const Value.absent(),
    required String syncStatus,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       uid = Value(uid),
       fullName = Value(fullName),
       phone = Value(phone),
       syncStatus = Value(syncStatus),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<UserProfileRow> custom({
    Expression<String>? id,
    Expression<String>? uid,
    Expression<String>? userId,
    Expression<String>? fullName,
    Expression<String>? phone,
    Expression<String>? bakeryName,
    Expression<String>? photoUrl,
    Expression<String>? photoPublicId,
    Expression<String>? localPhotoPath,
    Expression<String>? localPhotoThumbnailPath,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (userId != null) 'user_id': userId,
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (bakeryName != null) 'bakery_name': bakeryName,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (photoPublicId != null) 'photo_public_id': photoPublicId,
      if (localPhotoPath != null) 'local_photo_path': localPhotoPath,
      if (localPhotoThumbnailPath != null)
        'local_photo_thumbnail_path': localPhotoThumbnailPath,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? uid,
    Value<String?>? userId,
    Value<String>? fullName,
    Value<String>? phone,
    Value<String?>? bakeryName,
    Value<String?>? photoUrl,
    Value<String?>? photoPublicId,
    Value<String?>? localPhotoPath,
    Value<String?>? localPhotoThumbnailPath,
    Value<String>? syncStatus,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      bakeryName: bakeryName ?? this.bakeryName,
      photoUrl: photoUrl ?? this.photoUrl,
      photoPublicId: photoPublicId ?? this.photoPublicId,
      localPhotoPath: localPhotoPath ?? this.localPhotoPath,
      localPhotoThumbnailPath:
          localPhotoThumbnailPath ?? this.localPhotoThumbnailPath,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (bakeryName.present) {
      map['bakery_name'] = Variable<String>(bakeryName.value);
    }
    if (photoUrl.present) {
      map['photo_url'] = Variable<String>(photoUrl.value);
    }
    if (photoPublicId.present) {
      map['photo_public_id'] = Variable<String>(photoPublicId.value);
    }
    if (localPhotoPath.present) {
      map['local_photo_path'] = Variable<String>(localPhotoPath.value);
    }
    if (localPhotoThumbnailPath.present) {
      map['local_photo_thumbnail_path'] = Variable<String>(
        localPhotoThumbnailPath.value,
      );
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('userId: $userId, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('bakeryName: $bakeryName, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('photoPublicId: $photoPublicId, ')
          ..write('localPhotoPath: $localPhotoPath, ')
          ..write('localPhotoThumbnailPath: $localPhotoThumbnailPath, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BreadCollectionsTable extends BreadCollections
    with TableInfo<$BreadCollectionsTable, BreadCollectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BreadCollectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeCountMeta = const VerificationMeta(
    'recipeCount',
  );
  @override
  late final GeneratedColumn<int> recipeCount = GeneratedColumn<int>(
    'recipe_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    name,
    recipeCount,
    syncStatus,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bread_collections';
  @override
  VerificationContext validateIntegrity(
    Insertable<BreadCollectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('recipe_count')) {
      context.handle(
        _recipeCountMeta,
        recipeCount.isAcceptableOrUnknown(
          data['recipe_count']!,
          _recipeCountMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    } else if (isInserting) {
      context.missing(_syncStatusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BreadCollectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BreadCollectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      recipeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recipe_count'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BreadCollectionsTable createAlias(String alias) {
    return $BreadCollectionsTable(attachedDatabase, alias);
  }
}

class BreadCollectionRow extends DataClass
    implements Insertable<BreadCollectionRow> {
  final String id;
  final String? userId;
  final String name;
  final int recipeCount;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BreadCollectionRow({
    required this.id,
    this.userId,
    required this.name,
    required this.recipeCount,
    required this.syncStatus,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['name'] = Variable<String>(name);
    map['recipe_count'] = Variable<int>(recipeCount);
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BreadCollectionsCompanion toCompanion(bool nullToAbsent) {
    return BreadCollectionsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      name: Value(name),
      recipeCount: Value(recipeCount),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BreadCollectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BreadCollectionRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      recipeCount: serializer.fromJson<int>(json['recipeCount']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'name': serializer.toJson<String>(name),
      'recipeCount': serializer.toJson<int>(recipeCount),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BreadCollectionRow copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? name,
    int? recipeCount,
    String? syncStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BreadCollectionRow(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    name: name ?? this.name,
    recipeCount: recipeCount ?? this.recipeCount,
    syncStatus: syncStatus ?? this.syncStatus,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BreadCollectionRow copyWithCompanion(BreadCollectionsCompanion data) {
    return BreadCollectionRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      recipeCount: data.recipeCount.present
          ? data.recipeCount.value
          : this.recipeCount,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BreadCollectionRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('recipeCount: $recipeCount, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    name,
    recipeCount,
    syncStatus,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BreadCollectionRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.recipeCount == this.recipeCount &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BreadCollectionsCompanion extends UpdateCompanion<BreadCollectionRow> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> name;
  final Value<int> recipeCount;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const BreadCollectionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.recipeCount = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BreadCollectionsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String name,
    this.recipeCount = const Value.absent(),
    required String syncStatus,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       syncStatus = Value(syncStatus),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BreadCollectionRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<int>? recipeCount,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (recipeCount != null) 'recipe_count': recipeCount,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BreadCollectionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? name,
    Value<int>? recipeCount,
    Value<String>? syncStatus,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return BreadCollectionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      recipeCount: recipeCount ?? this.recipeCount,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (recipeCount.present) {
      map['recipe_count'] = Variable<int>(recipeCount.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BreadCollectionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('recipeCount: $recipeCount, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecipesTable extends Recipes with TableInfo<$RecipesTable, RecipeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _collectionIdMeta = const VerificationMeta(
    'collectionId',
  );
  @override
  late final GeneratedColumn<String> collectionId = GeneratedColumn<String>(
    'collection_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ingredientsListMeta = const VerificationMeta(
    'ingredientsList',
  );
  @override
  late final GeneratedColumn<String> ingredientsList = GeneratedColumn<String>(
    'ingredients_list',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prefermentDataMeta = const VerificationMeta(
    'prefermentData',
  );
  @override
  late final GeneratedColumn<String> prefermentData = GeneratedColumn<String>(
    'preferment_data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yieldConfigMeta = const VerificationMeta(
    'yieldConfig',
  );
  @override
  late final GeneratedColumn<String> yieldConfig = GeneratedColumn<String>(
    'yield_config',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portioningConfigMeta = const VerificationMeta(
    'portioningConfig',
  );
  @override
  late final GeneratedColumn<String> portioningConfig = GeneratedColumn<String>(
    'portioning_config',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _summaryRowsMeta = const VerificationMeta(
    'summaryRows',
  );
  @override
  late final GeneratedColumn<String> summaryRows = GeneratedColumn<String>(
    'summary_rows',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _summaryModeMeta = const VerificationMeta(
    'summaryMode',
  );
  @override
  late final GeneratedColumn<String> summaryMode = GeneratedColumn<String>(
    'summary_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scaleFactorMeta = const VerificationMeta(
    'scaleFactor',
  );
  @override
  late final GeneratedColumn<double> scaleFactor = GeneratedColumn<double>(
    'scale_factor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _hydrationPercentMeta = const VerificationMeta(
    'hydrationPercent',
  );
  @override
  late final GeneratedColumn<double> hydrationPercent = GeneratedColumn<double>(
    'hydration_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hydrationDiagnosticMeta =
      const VerificationMeta('hydrationDiagnostic');
  @override
  late final GeneratedColumn<String> hydrationDiagnostic =
      GeneratedColumn<String>(
        'hydration_diagnostic',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _bakedMassGramsMeta = const VerificationMeta(
    'bakedMassGrams',
  );
  @override
  late final GeneratedColumn<double> bakedMassGrams = GeneratedColumn<double>(
    'baked_mass_grams',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMassGramsMeta = const VerificationMeta(
    'totalMassGrams',
  );
  @override
  late final GeneratedColumn<double> totalMassGrams = GeneratedColumn<double>(
    'total_mass_grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationNameMeta = const VerificationMeta(
    'locationName',
  );
  @override
  late final GeneratedColumn<String> locationName = GeneratedColumn<String>(
    'location_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoUrlMeta = const VerificationMeta(
    'photoUrl',
  );
  @override
  late final GeneratedColumn<String> photoUrl = GeneratedColumn<String>(
    'photo_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoPublicIdMeta = const VerificationMeta(
    'photoPublicId',
  );
  @override
  late final GeneratedColumn<String> photoPublicId = GeneratedColumn<String>(
    'photo_public_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localPhotoPathMeta = const VerificationMeta(
    'localPhotoPath',
  );
  @override
  late final GeneratedColumn<String> localPhotoPath = GeneratedColumn<String>(
    'local_photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localPhotoThumbnailPathMeta =
      const VerificationMeta('localPhotoThumbnailPath');
  @override
  late final GeneratedColumn<String> localPhotoThumbnailPath =
      GeneratedColumn<String>(
        'local_photo_thumbnail_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    collectionId,
    title,
    notes,
    mode,
    ingredientsList,
    prefermentData,
    yieldConfig,
    portioningConfig,
    summaryRows,
    summaryMode,
    scaleFactor,
    hydrationPercent,
    hydrationDiagnostic,
    bakedMassGrams,
    totalMassGrams,
    latitude,
    longitude,
    locationName,
    photoUrl,
    photoPublicId,
    localPhotoPath,
    localPhotoThumbnailPath,
    syncStatus,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('collection_id')) {
      context.handle(
        _collectionIdMeta,
        collectionId.isAcceptableOrUnknown(
          data['collection_id']!,
          _collectionIdMeta,
        ),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('ingredients_list')) {
      context.handle(
        _ingredientsListMeta,
        ingredientsList.isAcceptableOrUnknown(
          data['ingredients_list']!,
          _ingredientsListMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ingredientsListMeta);
    }
    if (data.containsKey('preferment_data')) {
      context.handle(
        _prefermentDataMeta,
        prefermentData.isAcceptableOrUnknown(
          data['preferment_data']!,
          _prefermentDataMeta,
        ),
      );
    }
    if (data.containsKey('yield_config')) {
      context.handle(
        _yieldConfigMeta,
        yieldConfig.isAcceptableOrUnknown(
          data['yield_config']!,
          _yieldConfigMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_yieldConfigMeta);
    }
    if (data.containsKey('portioning_config')) {
      context.handle(
        _portioningConfigMeta,
        portioningConfig.isAcceptableOrUnknown(
          data['portioning_config']!,
          _portioningConfigMeta,
        ),
      );
    }
    if (data.containsKey('summary_rows')) {
      context.handle(
        _summaryRowsMeta,
        summaryRows.isAcceptableOrUnknown(
          data['summary_rows']!,
          _summaryRowsMeta,
        ),
      );
    }
    if (data.containsKey('summary_mode')) {
      context.handle(
        _summaryModeMeta,
        summaryMode.isAcceptableOrUnknown(
          data['summary_mode']!,
          _summaryModeMeta,
        ),
      );
    }
    if (data.containsKey('scale_factor')) {
      context.handle(
        _scaleFactorMeta,
        scaleFactor.isAcceptableOrUnknown(
          data['scale_factor']!,
          _scaleFactorMeta,
        ),
      );
    }
    if (data.containsKey('hydration_percent')) {
      context.handle(
        _hydrationPercentMeta,
        hydrationPercent.isAcceptableOrUnknown(
          data['hydration_percent']!,
          _hydrationPercentMeta,
        ),
      );
    }
    if (data.containsKey('hydration_diagnostic')) {
      context.handle(
        _hydrationDiagnosticMeta,
        hydrationDiagnostic.isAcceptableOrUnknown(
          data['hydration_diagnostic']!,
          _hydrationDiagnosticMeta,
        ),
      );
    }
    if (data.containsKey('baked_mass_grams')) {
      context.handle(
        _bakedMassGramsMeta,
        bakedMassGrams.isAcceptableOrUnknown(
          data['baked_mass_grams']!,
          _bakedMassGramsMeta,
        ),
      );
    }
    if (data.containsKey('total_mass_grams')) {
      context.handle(
        _totalMassGramsMeta,
        totalMassGrams.isAcceptableOrUnknown(
          data['total_mass_grams']!,
          _totalMassGramsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalMassGramsMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('location_name')) {
      context.handle(
        _locationNameMeta,
        locationName.isAcceptableOrUnknown(
          data['location_name']!,
          _locationNameMeta,
        ),
      );
    }
    if (data.containsKey('photo_url')) {
      context.handle(
        _photoUrlMeta,
        photoUrl.isAcceptableOrUnknown(data['photo_url']!, _photoUrlMeta),
      );
    }
    if (data.containsKey('photo_public_id')) {
      context.handle(
        _photoPublicIdMeta,
        photoPublicId.isAcceptableOrUnknown(
          data['photo_public_id']!,
          _photoPublicIdMeta,
        ),
      );
    }
    if (data.containsKey('local_photo_path')) {
      context.handle(
        _localPhotoPathMeta,
        localPhotoPath.isAcceptableOrUnknown(
          data['local_photo_path']!,
          _localPhotoPathMeta,
        ),
      );
    }
    if (data.containsKey('local_photo_thumbnail_path')) {
      context.handle(
        _localPhotoThumbnailPathMeta,
        localPhotoThumbnailPath.isAcceptableOrUnknown(
          data['local_photo_thumbnail_path']!,
          _localPhotoThumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    } else if (isInserting) {
      context.missing(_syncStatusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecipeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      collectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      ingredientsList: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ingredients_list'],
      )!,
      prefermentData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferment_data'],
      ),
      yieldConfig: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}yield_config'],
      )!,
      portioningConfig: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}portioning_config'],
      ),
      summaryRows: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary_rows'],
      ),
      summaryMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary_mode'],
      ),
      scaleFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}scale_factor'],
      )!,
      hydrationPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hydration_percent'],
      ),
      hydrationDiagnostic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hydration_diagnostic'],
      ),
      bakedMassGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}baked_mass_grams'],
      ),
      totalMassGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_mass_grams'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      locationName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_name'],
      ),
      photoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_url'],
      ),
      photoPublicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_public_id'],
      ),
      localPhotoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_photo_path'],
      ),
      localPhotoThumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_photo_thumbnail_path'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RecipesTable createAlias(String alias) {
    return $RecipesTable(attachedDatabase, alias);
  }
}

class RecipeRow extends DataClass implements Insertable<RecipeRow> {
  final String id;
  final String? userId;
  final String? collectionId;
  final String title;
  final String? notes;
  final String mode;
  final String ingredientsList;
  final String? prefermentData;
  final String yieldConfig;
  final String? portioningConfig;
  final String? summaryRows;
  final String? summaryMode;
  final double scaleFactor;
  final double? hydrationPercent;
  final String? hydrationDiagnostic;
  final double? bakedMassGrams;
  final double totalMassGrams;
  final double? latitude;
  final double? longitude;
  final String? locationName;
  final String? photoUrl;
  final String? photoPublicId;
  final String? localPhotoPath;
  final String? localPhotoThumbnailPath;
  final String syncStatus;
  final DateTime createdAt;
  final DateTime updatedAt;
  const RecipeRow({
    required this.id,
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
    required this.scaleFactor,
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
    required this.syncStatus,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    if (!nullToAbsent || collectionId != null) {
      map['collection_id'] = Variable<String>(collectionId);
    }
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['mode'] = Variable<String>(mode);
    map['ingredients_list'] = Variable<String>(ingredientsList);
    if (!nullToAbsent || prefermentData != null) {
      map['preferment_data'] = Variable<String>(prefermentData);
    }
    map['yield_config'] = Variable<String>(yieldConfig);
    if (!nullToAbsent || portioningConfig != null) {
      map['portioning_config'] = Variable<String>(portioningConfig);
    }
    if (!nullToAbsent || summaryRows != null) {
      map['summary_rows'] = Variable<String>(summaryRows);
    }
    if (!nullToAbsent || summaryMode != null) {
      map['summary_mode'] = Variable<String>(summaryMode);
    }
    map['scale_factor'] = Variable<double>(scaleFactor);
    if (!nullToAbsent || hydrationPercent != null) {
      map['hydration_percent'] = Variable<double>(hydrationPercent);
    }
    if (!nullToAbsent || hydrationDiagnostic != null) {
      map['hydration_diagnostic'] = Variable<String>(hydrationDiagnostic);
    }
    if (!nullToAbsent || bakedMassGrams != null) {
      map['baked_mass_grams'] = Variable<double>(bakedMassGrams);
    }
    map['total_mass_grams'] = Variable<double>(totalMassGrams);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || locationName != null) {
      map['location_name'] = Variable<String>(locationName);
    }
    if (!nullToAbsent || photoUrl != null) {
      map['photo_url'] = Variable<String>(photoUrl);
    }
    if (!nullToAbsent || photoPublicId != null) {
      map['photo_public_id'] = Variable<String>(photoPublicId);
    }
    if (!nullToAbsent || localPhotoPath != null) {
      map['local_photo_path'] = Variable<String>(localPhotoPath);
    }
    if (!nullToAbsent || localPhotoThumbnailPath != null) {
      map['local_photo_thumbnail_path'] = Variable<String>(
        localPhotoThumbnailPath,
      );
    }
    map['sync_status'] = Variable<String>(syncStatus);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RecipesCompanion toCompanion(bool nullToAbsent) {
    return RecipesCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      collectionId: collectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(collectionId),
      title: Value(title),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      mode: Value(mode),
      ingredientsList: Value(ingredientsList),
      prefermentData: prefermentData == null && nullToAbsent
          ? const Value.absent()
          : Value(prefermentData),
      yieldConfig: Value(yieldConfig),
      portioningConfig: portioningConfig == null && nullToAbsent
          ? const Value.absent()
          : Value(portioningConfig),
      summaryRows: summaryRows == null && nullToAbsent
          ? const Value.absent()
          : Value(summaryRows),
      summaryMode: summaryMode == null && nullToAbsent
          ? const Value.absent()
          : Value(summaryMode),
      scaleFactor: Value(scaleFactor),
      hydrationPercent: hydrationPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(hydrationPercent),
      hydrationDiagnostic: hydrationDiagnostic == null && nullToAbsent
          ? const Value.absent()
          : Value(hydrationDiagnostic),
      bakedMassGrams: bakedMassGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(bakedMassGrams),
      totalMassGrams: Value(totalMassGrams),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      locationName: locationName == null && nullToAbsent
          ? const Value.absent()
          : Value(locationName),
      photoUrl: photoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUrl),
      photoPublicId: photoPublicId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPublicId),
      localPhotoPath: localPhotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPhotoPath),
      localPhotoThumbnailPath: localPhotoThumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPhotoThumbnailPath),
      syncStatus: Value(syncStatus),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RecipeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      collectionId: serializer.fromJson<String?>(json['collectionId']),
      title: serializer.fromJson<String>(json['title']),
      notes: serializer.fromJson<String?>(json['notes']),
      mode: serializer.fromJson<String>(json['mode']),
      ingredientsList: serializer.fromJson<String>(json['ingredientsList']),
      prefermentData: serializer.fromJson<String?>(json['prefermentData']),
      yieldConfig: serializer.fromJson<String>(json['yieldConfig']),
      portioningConfig: serializer.fromJson<String?>(json['portioningConfig']),
      summaryRows: serializer.fromJson<String?>(json['summaryRows']),
      summaryMode: serializer.fromJson<String?>(json['summaryMode']),
      scaleFactor: serializer.fromJson<double>(json['scaleFactor']),
      hydrationPercent: serializer.fromJson<double?>(json['hydrationPercent']),
      hydrationDiagnostic: serializer.fromJson<String?>(
        json['hydrationDiagnostic'],
      ),
      bakedMassGrams: serializer.fromJson<double?>(json['bakedMassGrams']),
      totalMassGrams: serializer.fromJson<double>(json['totalMassGrams']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      locationName: serializer.fromJson<String?>(json['locationName']),
      photoUrl: serializer.fromJson<String?>(json['photoUrl']),
      photoPublicId: serializer.fromJson<String?>(json['photoPublicId']),
      localPhotoPath: serializer.fromJson<String?>(json['localPhotoPath']),
      localPhotoThumbnailPath: serializer.fromJson<String?>(
        json['localPhotoThumbnailPath'],
      ),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'collectionId': serializer.toJson<String?>(collectionId),
      'title': serializer.toJson<String>(title),
      'notes': serializer.toJson<String?>(notes),
      'mode': serializer.toJson<String>(mode),
      'ingredientsList': serializer.toJson<String>(ingredientsList),
      'prefermentData': serializer.toJson<String?>(prefermentData),
      'yieldConfig': serializer.toJson<String>(yieldConfig),
      'portioningConfig': serializer.toJson<String?>(portioningConfig),
      'summaryRows': serializer.toJson<String?>(summaryRows),
      'summaryMode': serializer.toJson<String?>(summaryMode),
      'scaleFactor': serializer.toJson<double>(scaleFactor),
      'hydrationPercent': serializer.toJson<double?>(hydrationPercent),
      'hydrationDiagnostic': serializer.toJson<String?>(hydrationDiagnostic),
      'bakedMassGrams': serializer.toJson<double?>(bakedMassGrams),
      'totalMassGrams': serializer.toJson<double>(totalMassGrams),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'locationName': serializer.toJson<String?>(locationName),
      'photoUrl': serializer.toJson<String?>(photoUrl),
      'photoPublicId': serializer.toJson<String?>(photoPublicId),
      'localPhotoPath': serializer.toJson<String?>(localPhotoPath),
      'localPhotoThumbnailPath': serializer.toJson<String?>(
        localPhotoThumbnailPath,
      ),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RecipeRow copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    Value<String?> collectionId = const Value.absent(),
    String? title,
    Value<String?> notes = const Value.absent(),
    String? mode,
    String? ingredientsList,
    Value<String?> prefermentData = const Value.absent(),
    String? yieldConfig,
    Value<String?> portioningConfig = const Value.absent(),
    Value<String?> summaryRows = const Value.absent(),
    Value<String?> summaryMode = const Value.absent(),
    double? scaleFactor,
    Value<double?> hydrationPercent = const Value.absent(),
    Value<String?> hydrationDiagnostic = const Value.absent(),
    Value<double?> bakedMassGrams = const Value.absent(),
    double? totalMassGrams,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<String?> locationName = const Value.absent(),
    Value<String?> photoUrl = const Value.absent(),
    Value<String?> photoPublicId = const Value.absent(),
    Value<String?> localPhotoPath = const Value.absent(),
    Value<String?> localPhotoThumbnailPath = const Value.absent(),
    String? syncStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => RecipeRow(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    collectionId: collectionId.present ? collectionId.value : this.collectionId,
    title: title ?? this.title,
    notes: notes.present ? notes.value : this.notes,
    mode: mode ?? this.mode,
    ingredientsList: ingredientsList ?? this.ingredientsList,
    prefermentData: prefermentData.present
        ? prefermentData.value
        : this.prefermentData,
    yieldConfig: yieldConfig ?? this.yieldConfig,
    portioningConfig: portioningConfig.present
        ? portioningConfig.value
        : this.portioningConfig,
    summaryRows: summaryRows.present ? summaryRows.value : this.summaryRows,
    summaryMode: summaryMode.present ? summaryMode.value : this.summaryMode,
    scaleFactor: scaleFactor ?? this.scaleFactor,
    hydrationPercent: hydrationPercent.present
        ? hydrationPercent.value
        : this.hydrationPercent,
    hydrationDiagnostic: hydrationDiagnostic.present
        ? hydrationDiagnostic.value
        : this.hydrationDiagnostic,
    bakedMassGrams: bakedMassGrams.present
        ? bakedMassGrams.value
        : this.bakedMassGrams,
    totalMassGrams: totalMassGrams ?? this.totalMassGrams,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    locationName: locationName.present ? locationName.value : this.locationName,
    photoUrl: photoUrl.present ? photoUrl.value : this.photoUrl,
    photoPublicId: photoPublicId.present
        ? photoPublicId.value
        : this.photoPublicId,
    localPhotoPath: localPhotoPath.present
        ? localPhotoPath.value
        : this.localPhotoPath,
    localPhotoThumbnailPath: localPhotoThumbnailPath.present
        ? localPhotoThumbnailPath.value
        : this.localPhotoThumbnailPath,
    syncStatus: syncStatus ?? this.syncStatus,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RecipeRow copyWithCompanion(RecipesCompanion data) {
    return RecipeRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      collectionId: data.collectionId.present
          ? data.collectionId.value
          : this.collectionId,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      mode: data.mode.present ? data.mode.value : this.mode,
      ingredientsList: data.ingredientsList.present
          ? data.ingredientsList.value
          : this.ingredientsList,
      prefermentData: data.prefermentData.present
          ? data.prefermentData.value
          : this.prefermentData,
      yieldConfig: data.yieldConfig.present
          ? data.yieldConfig.value
          : this.yieldConfig,
      portioningConfig: data.portioningConfig.present
          ? data.portioningConfig.value
          : this.portioningConfig,
      summaryRows: data.summaryRows.present
          ? data.summaryRows.value
          : this.summaryRows,
      summaryMode: data.summaryMode.present
          ? data.summaryMode.value
          : this.summaryMode,
      scaleFactor: data.scaleFactor.present
          ? data.scaleFactor.value
          : this.scaleFactor,
      hydrationPercent: data.hydrationPercent.present
          ? data.hydrationPercent.value
          : this.hydrationPercent,
      hydrationDiagnostic: data.hydrationDiagnostic.present
          ? data.hydrationDiagnostic.value
          : this.hydrationDiagnostic,
      bakedMassGrams: data.bakedMassGrams.present
          ? data.bakedMassGrams.value
          : this.bakedMassGrams,
      totalMassGrams: data.totalMassGrams.present
          ? data.totalMassGrams.value
          : this.totalMassGrams,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      locationName: data.locationName.present
          ? data.locationName.value
          : this.locationName,
      photoUrl: data.photoUrl.present ? data.photoUrl.value : this.photoUrl,
      photoPublicId: data.photoPublicId.present
          ? data.photoPublicId.value
          : this.photoPublicId,
      localPhotoPath: data.localPhotoPath.present
          ? data.localPhotoPath.value
          : this.localPhotoPath,
      localPhotoThumbnailPath: data.localPhotoThumbnailPath.present
          ? data.localPhotoThumbnailPath.value
          : this.localPhotoThumbnailPath,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('collectionId: $collectionId, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('mode: $mode, ')
          ..write('ingredientsList: $ingredientsList, ')
          ..write('prefermentData: $prefermentData, ')
          ..write('yieldConfig: $yieldConfig, ')
          ..write('portioningConfig: $portioningConfig, ')
          ..write('summaryRows: $summaryRows, ')
          ..write('summaryMode: $summaryMode, ')
          ..write('scaleFactor: $scaleFactor, ')
          ..write('hydrationPercent: $hydrationPercent, ')
          ..write('hydrationDiagnostic: $hydrationDiagnostic, ')
          ..write('bakedMassGrams: $bakedMassGrams, ')
          ..write('totalMassGrams: $totalMassGrams, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('locationName: $locationName, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('photoPublicId: $photoPublicId, ')
          ..write('localPhotoPath: $localPhotoPath, ')
          ..write('localPhotoThumbnailPath: $localPhotoThumbnailPath, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    userId,
    collectionId,
    title,
    notes,
    mode,
    ingredientsList,
    prefermentData,
    yieldConfig,
    portioningConfig,
    summaryRows,
    summaryMode,
    scaleFactor,
    hydrationPercent,
    hydrationDiagnostic,
    bakedMassGrams,
    totalMassGrams,
    latitude,
    longitude,
    locationName,
    photoUrl,
    photoPublicId,
    localPhotoPath,
    localPhotoThumbnailPath,
    syncStatus,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.collectionId == this.collectionId &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.mode == this.mode &&
          other.ingredientsList == this.ingredientsList &&
          other.prefermentData == this.prefermentData &&
          other.yieldConfig == this.yieldConfig &&
          other.portioningConfig == this.portioningConfig &&
          other.summaryRows == this.summaryRows &&
          other.summaryMode == this.summaryMode &&
          other.scaleFactor == this.scaleFactor &&
          other.hydrationPercent == this.hydrationPercent &&
          other.hydrationDiagnostic == this.hydrationDiagnostic &&
          other.bakedMassGrams == this.bakedMassGrams &&
          other.totalMassGrams == this.totalMassGrams &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.locationName == this.locationName &&
          other.photoUrl == this.photoUrl &&
          other.photoPublicId == this.photoPublicId &&
          other.localPhotoPath == this.localPhotoPath &&
          other.localPhotoThumbnailPath == this.localPhotoThumbnailPath &&
          other.syncStatus == this.syncStatus &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RecipesCompanion extends UpdateCompanion<RecipeRow> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String?> collectionId;
  final Value<String> title;
  final Value<String?> notes;
  final Value<String> mode;
  final Value<String> ingredientsList;
  final Value<String?> prefermentData;
  final Value<String> yieldConfig;
  final Value<String?> portioningConfig;
  final Value<String?> summaryRows;
  final Value<String?> summaryMode;
  final Value<double> scaleFactor;
  final Value<double?> hydrationPercent;
  final Value<String?> hydrationDiagnostic;
  final Value<double?> bakedMassGrams;
  final Value<double> totalMassGrams;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<String?> locationName;
  final Value<String?> photoUrl;
  final Value<String?> photoPublicId;
  final Value<String?> localPhotoPath;
  final Value<String?> localPhotoThumbnailPath;
  final Value<String> syncStatus;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const RecipesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.collectionId = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.mode = const Value.absent(),
    this.ingredientsList = const Value.absent(),
    this.prefermentData = const Value.absent(),
    this.yieldConfig = const Value.absent(),
    this.portioningConfig = const Value.absent(),
    this.summaryRows = const Value.absent(),
    this.summaryMode = const Value.absent(),
    this.scaleFactor = const Value.absent(),
    this.hydrationPercent = const Value.absent(),
    this.hydrationDiagnostic = const Value.absent(),
    this.bakedMassGrams = const Value.absent(),
    this.totalMassGrams = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.locationName = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.photoPublicId = const Value.absent(),
    this.localPhotoPath = const Value.absent(),
    this.localPhotoThumbnailPath = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipesCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    this.collectionId = const Value.absent(),
    required String title,
    this.notes = const Value.absent(),
    required String mode,
    required String ingredientsList,
    this.prefermentData = const Value.absent(),
    required String yieldConfig,
    this.portioningConfig = const Value.absent(),
    this.summaryRows = const Value.absent(),
    this.summaryMode = const Value.absent(),
    this.scaleFactor = const Value.absent(),
    this.hydrationPercent = const Value.absent(),
    this.hydrationDiagnostic = const Value.absent(),
    this.bakedMassGrams = const Value.absent(),
    required double totalMassGrams,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.locationName = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.photoPublicId = const Value.absent(),
    this.localPhotoPath = const Value.absent(),
    this.localPhotoThumbnailPath = const Value.absent(),
    required String syncStatus,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       mode = Value(mode),
       ingredientsList = Value(ingredientsList),
       yieldConfig = Value(yieldConfig),
       totalMassGrams = Value(totalMassGrams),
       syncStatus = Value(syncStatus),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RecipeRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? collectionId,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<String>? mode,
    Expression<String>? ingredientsList,
    Expression<String>? prefermentData,
    Expression<String>? yieldConfig,
    Expression<String>? portioningConfig,
    Expression<String>? summaryRows,
    Expression<String>? summaryMode,
    Expression<double>? scaleFactor,
    Expression<double>? hydrationPercent,
    Expression<String>? hydrationDiagnostic,
    Expression<double>? bakedMassGrams,
    Expression<double>? totalMassGrams,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? locationName,
    Expression<String>? photoUrl,
    Expression<String>? photoPublicId,
    Expression<String>? localPhotoPath,
    Expression<String>? localPhotoThumbnailPath,
    Expression<String>? syncStatus,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (collectionId != null) 'collection_id': collectionId,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (mode != null) 'mode': mode,
      if (ingredientsList != null) 'ingredients_list': ingredientsList,
      if (prefermentData != null) 'preferment_data': prefermentData,
      if (yieldConfig != null) 'yield_config': yieldConfig,
      if (portioningConfig != null) 'portioning_config': portioningConfig,
      if (summaryRows != null) 'summary_rows': summaryRows,
      if (summaryMode != null) 'summary_mode': summaryMode,
      if (scaleFactor != null) 'scale_factor': scaleFactor,
      if (hydrationPercent != null) 'hydration_percent': hydrationPercent,
      if (hydrationDiagnostic != null)
        'hydration_diagnostic': hydrationDiagnostic,
      if (bakedMassGrams != null) 'baked_mass_grams': bakedMassGrams,
      if (totalMassGrams != null) 'total_mass_grams': totalMassGrams,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (locationName != null) 'location_name': locationName,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (photoPublicId != null) 'photo_public_id': photoPublicId,
      if (localPhotoPath != null) 'local_photo_path': localPhotoPath,
      if (localPhotoThumbnailPath != null)
        'local_photo_thumbnail_path': localPhotoThumbnailPath,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipesCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String?>? collectionId,
    Value<String>? title,
    Value<String?>? notes,
    Value<String>? mode,
    Value<String>? ingredientsList,
    Value<String?>? prefermentData,
    Value<String>? yieldConfig,
    Value<String?>? portioningConfig,
    Value<String?>? summaryRows,
    Value<String?>? summaryMode,
    Value<double>? scaleFactor,
    Value<double?>? hydrationPercent,
    Value<String?>? hydrationDiagnostic,
    Value<double?>? bakedMassGrams,
    Value<double>? totalMassGrams,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<String?>? locationName,
    Value<String?>? photoUrl,
    Value<String?>? photoPublicId,
    Value<String?>? localPhotoPath,
    Value<String?>? localPhotoThumbnailPath,
    Value<String>? syncStatus,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return RecipesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      collectionId: collectionId ?? this.collectionId,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      mode: mode ?? this.mode,
      ingredientsList: ingredientsList ?? this.ingredientsList,
      prefermentData: prefermentData ?? this.prefermentData,
      yieldConfig: yieldConfig ?? this.yieldConfig,
      portioningConfig: portioningConfig ?? this.portioningConfig,
      summaryRows: summaryRows ?? this.summaryRows,
      summaryMode: summaryMode ?? this.summaryMode,
      scaleFactor: scaleFactor ?? this.scaleFactor,
      hydrationPercent: hydrationPercent ?? this.hydrationPercent,
      hydrationDiagnostic: hydrationDiagnostic ?? this.hydrationDiagnostic,
      bakedMassGrams: bakedMassGrams ?? this.bakedMassGrams,
      totalMassGrams: totalMassGrams ?? this.totalMassGrams,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationName: locationName ?? this.locationName,
      photoUrl: photoUrl ?? this.photoUrl,
      photoPublicId: photoPublicId ?? this.photoPublicId,
      localPhotoPath: localPhotoPath ?? this.localPhotoPath,
      localPhotoThumbnailPath:
          localPhotoThumbnailPath ?? this.localPhotoThumbnailPath,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (collectionId.present) {
      map['collection_id'] = Variable<String>(collectionId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (ingredientsList.present) {
      map['ingredients_list'] = Variable<String>(ingredientsList.value);
    }
    if (prefermentData.present) {
      map['preferment_data'] = Variable<String>(prefermentData.value);
    }
    if (yieldConfig.present) {
      map['yield_config'] = Variable<String>(yieldConfig.value);
    }
    if (portioningConfig.present) {
      map['portioning_config'] = Variable<String>(portioningConfig.value);
    }
    if (summaryRows.present) {
      map['summary_rows'] = Variable<String>(summaryRows.value);
    }
    if (summaryMode.present) {
      map['summary_mode'] = Variable<String>(summaryMode.value);
    }
    if (scaleFactor.present) {
      map['scale_factor'] = Variable<double>(scaleFactor.value);
    }
    if (hydrationPercent.present) {
      map['hydration_percent'] = Variable<double>(hydrationPercent.value);
    }
    if (hydrationDiagnostic.present) {
      map['hydration_diagnostic'] = Variable<String>(hydrationDiagnostic.value);
    }
    if (bakedMassGrams.present) {
      map['baked_mass_grams'] = Variable<double>(bakedMassGrams.value);
    }
    if (totalMassGrams.present) {
      map['total_mass_grams'] = Variable<double>(totalMassGrams.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (locationName.present) {
      map['location_name'] = Variable<String>(locationName.value);
    }
    if (photoUrl.present) {
      map['photo_url'] = Variable<String>(photoUrl.value);
    }
    if (photoPublicId.present) {
      map['photo_public_id'] = Variable<String>(photoPublicId.value);
    }
    if (localPhotoPath.present) {
      map['local_photo_path'] = Variable<String>(localPhotoPath.value);
    }
    if (localPhotoThumbnailPath.present) {
      map['local_photo_thumbnail_path'] = Variable<String>(
        localPhotoThumbnailPath.value,
      );
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('collectionId: $collectionId, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('mode: $mode, ')
          ..write('ingredientsList: $ingredientsList, ')
          ..write('prefermentData: $prefermentData, ')
          ..write('yieldConfig: $yieldConfig, ')
          ..write('portioningConfig: $portioningConfig, ')
          ..write('summaryRows: $summaryRows, ')
          ..write('summaryMode: $summaryMode, ')
          ..write('scaleFactor: $scaleFactor, ')
          ..write('hydrationPercent: $hydrationPercent, ')
          ..write('hydrationDiagnostic: $hydrationDiagnostic, ')
          ..write('bakedMassGrams: $bakedMassGrams, ')
          ..write('totalMassGrams: $totalMassGrams, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('locationName: $locationName, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('photoPublicId: $photoPublicId, ')
          ..write('localPhotoPath: $localPhotoPath, ')
          ..write('localPhotoThumbnailPath: $localPhotoThumbnailPath, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CalculationCacheTable extends CalculationCache
    with TableInfo<$CalculationCacheTable, CalculationCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalculationCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inputSnapshotJsonMeta = const VerificationMeta(
    'inputSnapshotJson',
  );
  @override
  late final GeneratedColumn<String> inputSnapshotJson =
      GeneratedColumn<String>(
        'input_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _resultSnapshotJsonMeta =
      const VerificationMeta('resultSnapshotJson');
  @override
  late final GeneratedColumn<String> resultSnapshotJson =
      GeneratedColumn<String>(
        'result_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    timestamp,
    mode,
    inputSnapshotJson,
    resultSnapshotJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calculation_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalculationCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('input_snapshot_json')) {
      context.handle(
        _inputSnapshotJsonMeta,
        inputSnapshotJson.isAcceptableOrUnknown(
          data['input_snapshot_json']!,
          _inputSnapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_inputSnapshotJsonMeta);
    }
    if (data.containsKey('result_snapshot_json')) {
      context.handle(
        _resultSnapshotJsonMeta,
        resultSnapshotJson.isAcceptableOrUnknown(
          data['result_snapshot_json']!,
          _resultSnapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resultSnapshotJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CalculationCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalculationCacheData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      inputSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}input_snapshot_json'],
      )!,
      resultSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_snapshot_json'],
      )!,
    );
  }

  @override
  $CalculationCacheTable createAlias(String alias) {
    return $CalculationCacheTable(attachedDatabase, alias);
  }
}

class CalculationCacheData extends DataClass
    implements Insertable<CalculationCacheData> {
  final String id;
  final DateTime timestamp;
  final String mode;
  final String inputSnapshotJson;
  final String resultSnapshotJson;
  const CalculationCacheData({
    required this.id,
    required this.timestamp,
    required this.mode,
    required this.inputSnapshotJson,
    required this.resultSnapshotJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['mode'] = Variable<String>(mode);
    map['input_snapshot_json'] = Variable<String>(inputSnapshotJson);
    map['result_snapshot_json'] = Variable<String>(resultSnapshotJson);
    return map;
  }

  CalculationCacheCompanion toCompanion(bool nullToAbsent) {
    return CalculationCacheCompanion(
      id: Value(id),
      timestamp: Value(timestamp),
      mode: Value(mode),
      inputSnapshotJson: Value(inputSnapshotJson),
      resultSnapshotJson: Value(resultSnapshotJson),
    );
  }

  factory CalculationCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalculationCacheData(
      id: serializer.fromJson<String>(json['id']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      mode: serializer.fromJson<String>(json['mode']),
      inputSnapshotJson: serializer.fromJson<String>(json['inputSnapshotJson']),
      resultSnapshotJson: serializer.fromJson<String>(
        json['resultSnapshotJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'mode': serializer.toJson<String>(mode),
      'inputSnapshotJson': serializer.toJson<String>(inputSnapshotJson),
      'resultSnapshotJson': serializer.toJson<String>(resultSnapshotJson),
    };
  }

  CalculationCacheData copyWith({
    String? id,
    DateTime? timestamp,
    String? mode,
    String? inputSnapshotJson,
    String? resultSnapshotJson,
  }) => CalculationCacheData(
    id: id ?? this.id,
    timestamp: timestamp ?? this.timestamp,
    mode: mode ?? this.mode,
    inputSnapshotJson: inputSnapshotJson ?? this.inputSnapshotJson,
    resultSnapshotJson: resultSnapshotJson ?? this.resultSnapshotJson,
  );
  CalculationCacheData copyWithCompanion(CalculationCacheCompanion data) {
    return CalculationCacheData(
      id: data.id.present ? data.id.value : this.id,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      mode: data.mode.present ? data.mode.value : this.mode,
      inputSnapshotJson: data.inputSnapshotJson.present
          ? data.inputSnapshotJson.value
          : this.inputSnapshotJson,
      resultSnapshotJson: data.resultSnapshotJson.present
          ? data.resultSnapshotJson.value
          : this.resultSnapshotJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalculationCacheData(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('mode: $mode, ')
          ..write('inputSnapshotJson: $inputSnapshotJson, ')
          ..write('resultSnapshotJson: $resultSnapshotJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, timestamp, mode, inputSnapshotJson, resultSnapshotJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalculationCacheData &&
          other.id == this.id &&
          other.timestamp == this.timestamp &&
          other.mode == this.mode &&
          other.inputSnapshotJson == this.inputSnapshotJson &&
          other.resultSnapshotJson == this.resultSnapshotJson);
}

class CalculationCacheCompanion extends UpdateCompanion<CalculationCacheData> {
  final Value<String> id;
  final Value<DateTime> timestamp;
  final Value<String> mode;
  final Value<String> inputSnapshotJson;
  final Value<String> resultSnapshotJson;
  final Value<int> rowid;
  const CalculationCacheCompanion({
    this.id = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.mode = const Value.absent(),
    this.inputSnapshotJson = const Value.absent(),
    this.resultSnapshotJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalculationCacheCompanion.insert({
    required String id,
    required DateTime timestamp,
    required String mode,
    required String inputSnapshotJson,
    required String resultSnapshotJson,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp),
       mode = Value(mode),
       inputSnapshotJson = Value(inputSnapshotJson),
       resultSnapshotJson = Value(resultSnapshotJson);
  static Insertable<CalculationCacheData> custom({
    Expression<String>? id,
    Expression<DateTime>? timestamp,
    Expression<String>? mode,
    Expression<String>? inputSnapshotJson,
    Expression<String>? resultSnapshotJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (timestamp != null) 'timestamp': timestamp,
      if (mode != null) 'mode': mode,
      if (inputSnapshotJson != null) 'input_snapshot_json': inputSnapshotJson,
      if (resultSnapshotJson != null)
        'result_snapshot_json': resultSnapshotJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalculationCacheCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? timestamp,
    Value<String>? mode,
    Value<String>? inputSnapshotJson,
    Value<String>? resultSnapshotJson,
    Value<int>? rowid,
  }) {
    return CalculationCacheCompanion(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      mode: mode ?? this.mode,
      inputSnapshotJson: inputSnapshotJson ?? this.inputSnapshotJson,
      resultSnapshotJson: resultSnapshotJson ?? this.resultSnapshotJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (inputSnapshotJson.present) {
      map['input_snapshot_json'] = Variable<String>(inputSnapshotJson.value);
    }
    if (resultSnapshotJson.present) {
      map['result_snapshot_json'] = Variable<String>(resultSnapshotJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalculationCacheCompanion(')
          ..write('id: $id, ')
          ..write('timestamp: $timestamp, ')
          ..write('mode: $mode, ')
          ..write('inputSnapshotJson: $inputSnapshotJson, ')
          ..write('resultSnapshotJson: $resultSnapshotJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingCloudinaryDeletionsTable extends PendingCloudinaryDeletions
    with
        TableInfo<$PendingCloudinaryDeletionsTable, PendingCloudinaryDeletion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingCloudinaryDeletionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publicIdMeta = const VerificationMeta(
    'publicId',
  );
  @override
  late final GeneratedColumn<String> publicId = GeneratedColumn<String>(
    'public_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    publicId,
    attempts,
    lastError,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_cloudinary_deletions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingCloudinaryDeletion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('public_id')) {
      context.handle(
        _publicIdMeta,
        publicId.isAcceptableOrUnknown(data['public_id']!, _publicIdMeta),
      );
    } else if (isInserting) {
      context.missing(_publicIdMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingCloudinaryDeletion map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingCloudinaryDeletion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      publicId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_id'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PendingCloudinaryDeletionsTable createAlias(String alias) {
    return $PendingCloudinaryDeletionsTable(attachedDatabase, alias);
  }
}

class PendingCloudinaryDeletion extends DataClass
    implements Insertable<PendingCloudinaryDeletion> {
  final String id;
  final String publicId;
  final int attempts;
  final String? lastError;
  final DateTime createdAt;
  const PendingCloudinaryDeletion({
    required this.id,
    required this.publicId,
    required this.attempts,
    this.lastError,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['public_id'] = Variable<String>(publicId);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PendingCloudinaryDeletionsCompanion toCompanion(bool nullToAbsent) {
    return PendingCloudinaryDeletionsCompanion(
      id: Value(id),
      publicId: Value(publicId),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
    );
  }

  factory PendingCloudinaryDeletion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingCloudinaryDeletion(
      id: serializer.fromJson<String>(json['id']),
      publicId: serializer.fromJson<String>(json['publicId']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'publicId': serializer.toJson<String>(publicId),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PendingCloudinaryDeletion copyWith({
    String? id,
    String? publicId,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    DateTime? createdAt,
  }) => PendingCloudinaryDeletion(
    id: id ?? this.id,
    publicId: publicId ?? this.publicId,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
  );
  PendingCloudinaryDeletion copyWithCompanion(
    PendingCloudinaryDeletionsCompanion data,
  ) {
    return PendingCloudinaryDeletion(
      id: data.id.present ? data.id.value : this.id,
      publicId: data.publicId.present ? data.publicId.value : this.publicId,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingCloudinaryDeletion(')
          ..write('id: $id, ')
          ..write('publicId: $publicId, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, publicId, attempts, lastError, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingCloudinaryDeletion &&
          other.id == this.id &&
          other.publicId == this.publicId &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt);
}

class PendingCloudinaryDeletionsCompanion
    extends UpdateCompanion<PendingCloudinaryDeletion> {
  final Value<String> id;
  final Value<String> publicId;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PendingCloudinaryDeletionsCompanion({
    this.id = const Value.absent(),
    this.publicId = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingCloudinaryDeletionsCompanion.insert({
    required String id,
    required String publicId,
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       publicId = Value(publicId),
       createdAt = Value(createdAt);
  static Insertable<PendingCloudinaryDeletion> custom({
    Expression<String>? id,
    Expression<String>? publicId,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (publicId != null) 'public_id': publicId,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingCloudinaryDeletionsCompanion copyWith({
    Value<String>? id,
    Value<String>? publicId,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PendingCloudinaryDeletionsCompanion(
      id: id ?? this.id,
      publicId: publicId ?? this.publicId,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (publicId.present) {
      map['public_id'] = Variable<String>(publicId.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingCloudinaryDeletionsCompanion(')
          ..write('id: $id, ')
          ..write('publicId: $publicId, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $BreadCollectionsTable breadCollections = $BreadCollectionsTable(
    this,
  );
  late final $RecipesTable recipes = $RecipesTable(this);
  late final $CalculationCacheTable calculationCache = $CalculationCacheTable(
    this,
  );
  late final $PendingCloudinaryDeletionsTable pendingCloudinaryDeletions =
      $PendingCloudinaryDeletionsTable(this);
  late final Index recipesCollectionUpdatedIdx = Index(
    'recipes_collection_updated_idx',
    'CREATE INDEX recipes_collection_updated_idx ON recipes (collection_id, updated_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProfiles,
    breadCollections,
    recipes,
    calculationCache,
    pendingCloudinaryDeletions,
    recipesCollectionUpdatedIdx,
  ];
}

typedef $$UserProfilesTableCreateCompanionBuilder =
    UserProfilesCompanion Function({
      required String id,
      required String uid,
      Value<String?> userId,
      required String fullName,
      required String phone,
      Value<String?> bakeryName,
      Value<String?> photoUrl,
      Value<String?> photoPublicId,
      Value<String?> localPhotoPath,
      Value<String?> localPhotoThumbnailPath,
      required String syncStatus,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$UserProfilesTableUpdateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<String> id,
      Value<String> uid,
      Value<String?> userId,
      Value<String> fullName,
      Value<String> phone,
      Value<String?> bakeryName,
      Value<String?> photoUrl,
      Value<String?> photoPublicId,
      Value<String?> localPhotoPath,
      Value<String?> localPhotoThumbnailPath,
      Value<String> syncStatus,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bakeryName => $composableBuilder(
    column: $table.bakeryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPublicId => $composableBuilder(
    column: $table.photoPublicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPhotoPath => $composableBuilder(
    column: $table.localPhotoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPhotoThumbnailPath => $composableBuilder(
    column: $table.localPhotoThumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bakeryName => $composableBuilder(
    column: $table.bakeryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPublicId => $composableBuilder(
    column: $table.photoPublicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPhotoPath => $composableBuilder(
    column: $table.localPhotoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPhotoThumbnailPath => $composableBuilder(
    column: $table.localPhotoThumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get bakeryName => $composableBuilder(
    column: $table.bakeryName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoUrl =>
      $composableBuilder(column: $table.photoUrl, builder: (column) => column);

  GeneratedColumn<String> get photoPublicId => $composableBuilder(
    column: $table.photoPublicId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPhotoPath => $composableBuilder(
    column: $table.localPhotoPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPhotoThumbnailPath => $composableBuilder(
    column: $table.localPhotoThumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfilesTable,
          UserProfileRow,
          $$UserProfilesTableFilterComposer,
          $$UserProfilesTableOrderingComposer,
          $$UserProfilesTableAnnotationComposer,
          $$UserProfilesTableCreateCompanionBuilder,
          $$UserProfilesTableUpdateCompanionBuilder,
          (
            UserProfileRow,
            BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfileRow>,
          ),
          UserProfileRow,
          PrefetchHooks Function()
        > {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String> phone = const Value.absent(),
                Value<String?> bakeryName = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<String?> photoPublicId = const Value.absent(),
                Value<String?> localPhotoPath = const Value.absent(),
                Value<String?> localPhotoThumbnailPath = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion(
                id: id,
                uid: uid,
                userId: userId,
                fullName: fullName,
                phone: phone,
                bakeryName: bakeryName,
                photoUrl: photoUrl,
                photoPublicId: photoPublicId,
                localPhotoPath: localPhotoPath,
                localPhotoThumbnailPath: localPhotoThumbnailPath,
                syncStatus: syncStatus,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String uid,
                Value<String?> userId = const Value.absent(),
                required String fullName,
                required String phone,
                Value<String?> bakeryName = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<String?> photoPublicId = const Value.absent(),
                Value<String?> localPhotoPath = const Value.absent(),
                Value<String?> localPhotoThumbnailPath = const Value.absent(),
                required String syncStatus,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion.insert(
                id: id,
                uid: uid,
                userId: userId,
                fullName: fullName,
                phone: phone,
                bakeryName: bakeryName,
                photoUrl: photoUrl,
                photoPublicId: photoPublicId,
                localPhotoPath: localPhotoPath,
                localPhotoThumbnailPath: localPhotoThumbnailPath,
                syncStatus: syncStatus,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProfilesTable, UserProfileRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserProfilesTable,
                    UserProfileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfilesTable,
      UserProfileRow,
      $$UserProfilesTableFilterComposer,
      $$UserProfilesTableOrderingComposer,
      $$UserProfilesTableAnnotationComposer,
      $$UserProfilesTableCreateCompanionBuilder,
      $$UserProfilesTableUpdateCompanionBuilder,
      (
        UserProfileRow,
        BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfileRow>,
      ),
      UserProfileRow,
      PrefetchHooks Function()
    >;
typedef $$BreadCollectionsTableCreateCompanionBuilder =
    BreadCollectionsCompanion Function({
      required String id,
      Value<String?> userId,
      required String name,
      Value<int> recipeCount,
      required String syncStatus,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$BreadCollectionsTableUpdateCompanionBuilder =
    BreadCollectionsCompanion Function({
      Value<String> id,
      Value<String?> userId,
      Value<String> name,
      Value<int> recipeCount,
      Value<String> syncStatus,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$BreadCollectionsTableFilterComposer
    extends Composer<_$AppDatabase, $BreadCollectionsTable> {
  $$BreadCollectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recipeCount => $composableBuilder(
    column: $table.recipeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BreadCollectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $BreadCollectionsTable> {
  $$BreadCollectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recipeCount => $composableBuilder(
    column: $table.recipeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BreadCollectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BreadCollectionsTable> {
  $$BreadCollectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get recipeCount => $composableBuilder(
    column: $table.recipeCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$BreadCollectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BreadCollectionsTable,
          BreadCollectionRow,
          $$BreadCollectionsTableFilterComposer,
          $$BreadCollectionsTableOrderingComposer,
          $$BreadCollectionsTableAnnotationComposer,
          $$BreadCollectionsTableCreateCompanionBuilder,
          $$BreadCollectionsTableUpdateCompanionBuilder,
          (
            BreadCollectionRow,
            BaseReferences<
              _$AppDatabase,
              $BreadCollectionsTable,
              BreadCollectionRow
            >,
          ),
          BreadCollectionRow,
          PrefetchHooks Function()
        > {
  $$BreadCollectionsTableTableManager(
    _$AppDatabase db,
    $BreadCollectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BreadCollectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BreadCollectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BreadCollectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> recipeCount = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BreadCollectionsCompanion(
                id: id,
                userId: userId,
                name: name,
                recipeCount: recipeCount,
                syncStatus: syncStatus,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String name,
                Value<int> recipeCount = const Value.absent(),
                required String syncStatus,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BreadCollectionsCompanion.insert(
                id: id,
                userId: userId,
                name: name,
                recipeCount: recipeCount,
                syncStatus: syncStatus,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BreadCollectionsTable, BreadCollectionRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $BreadCollectionsTable,
                    BreadCollectionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BreadCollectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BreadCollectionsTable,
      BreadCollectionRow,
      $$BreadCollectionsTableFilterComposer,
      $$BreadCollectionsTableOrderingComposer,
      $$BreadCollectionsTableAnnotationComposer,
      $$BreadCollectionsTableCreateCompanionBuilder,
      $$BreadCollectionsTableUpdateCompanionBuilder,
      (
        BreadCollectionRow,
        BaseReferences<
          _$AppDatabase,
          $BreadCollectionsTable,
          BreadCollectionRow
        >,
      ),
      BreadCollectionRow,
      PrefetchHooks Function()
    >;
typedef $$RecipesTableCreateCompanionBuilder = RecipesCompanion Function({
  required String id,
  Value<String?> userId,
  Value<String?> collectionId,
  required String title,
  Value<String?> notes,
  required String mode,
  required String ingredientsList,
  Value<String?> prefermentData,
  required String yieldConfig,
  Value<String?> portioningConfig,
  Value<String?> summaryRows,
  Value<String?> summaryMode,
  Value<double> scaleFactor,
  Value<double?> hydrationPercent,
  Value<String?> hydrationDiagnostic,
  Value<double?> bakedMassGrams,
  required double totalMassGrams,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<String?> locationName,
  Value<String?> photoUrl,
  Value<String?> photoPublicId,
  Value<String?> localPhotoPath,
  Value<String?> localPhotoThumbnailPath,
  required String syncStatus,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$RecipesTableUpdateCompanionBuilder = RecipesCompanion Function({
  Value<String> id,
  Value<String?> userId,
  Value<String?> collectionId,
  Value<String> title,
  Value<String?> notes,
  Value<String> mode,
  Value<String> ingredientsList,
  Value<String?> prefermentData,
  Value<String> yieldConfig,
  Value<String?> portioningConfig,
  Value<String?> summaryRows,
  Value<String?> summaryMode,
  Value<double> scaleFactor,
  Value<double?> hydrationPercent,
  Value<String?> hydrationDiagnostic,
  Value<double?> bakedMassGrams,
  Value<double> totalMassGrams,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<String?> locationName,
  Value<String?> photoUrl,
  Value<String?> photoPublicId,
  Value<String?> localPhotoPath,
  Value<String?> localPhotoThumbnailPath,
  Value<String> syncStatus,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$RecipesTableFilterComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ingredientsList => $composableBuilder(
    column: $table.ingredientsList,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prefermentData => $composableBuilder(
    column: $table.prefermentData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get yieldConfig => $composableBuilder(
    column: $table.yieldConfig,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get portioningConfig => $composableBuilder(
    column: $table.portioningConfig,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summaryRows => $composableBuilder(
    column: $table.summaryRows,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summaryMode => $composableBuilder(
    column: $table.summaryMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scaleFactor => $composableBuilder(
    column: $table.scaleFactor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hydrationPercent => $composableBuilder(
    column: $table.hydrationPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hydrationDiagnostic => $composableBuilder(
    column: $table.hydrationDiagnostic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bakedMassGrams => $composableBuilder(
    column: $table.bakedMassGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalMassGrams => $composableBuilder(
    column: $table.totalMassGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationName => $composableBuilder(
    column: $table.locationName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPublicId => $composableBuilder(
    column: $table.photoPublicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPhotoPath => $composableBuilder(
    column: $table.localPhotoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPhotoThumbnailPath => $composableBuilder(
    column: $table.localPhotoThumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecipesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ingredientsList => $composableBuilder(
    column: $table.ingredientsList,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prefermentData => $composableBuilder(
    column: $table.prefermentData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get yieldConfig => $composableBuilder(
    column: $table.yieldConfig,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get portioningConfig => $composableBuilder(
    column: $table.portioningConfig,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summaryRows => $composableBuilder(
    column: $table.summaryRows,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summaryMode => $composableBuilder(
    column: $table.summaryMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scaleFactor => $composableBuilder(
    column: $table.scaleFactor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hydrationPercent => $composableBuilder(
    column: $table.hydrationPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hydrationDiagnostic => $composableBuilder(
    column: $table.hydrationDiagnostic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bakedMassGrams => $composableBuilder(
    column: $table.bakedMassGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalMassGrams => $composableBuilder(
    column: $table.totalMassGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationName => $composableBuilder(
    column: $table.locationName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPublicId => $composableBuilder(
    column: $table.photoPublicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPhotoPath => $composableBuilder(
    column: $table.localPhotoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPhotoThumbnailPath => $composableBuilder(
    column: $table.localPhotoThumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get collectionId => $composableBuilder(
    column: $table.collectionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get ingredientsList => $composableBuilder(
    column: $table.ingredientsList,
    builder: (column) => column,
  );

  GeneratedColumn<String> get prefermentData => $composableBuilder(
    column: $table.prefermentData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get yieldConfig => $composableBuilder(
    column: $table.yieldConfig,
    builder: (column) => column,
  );

  GeneratedColumn<String> get portioningConfig => $composableBuilder(
    column: $table.portioningConfig,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summaryRows => $composableBuilder(
    column: $table.summaryRows,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summaryMode => $composableBuilder(
    column: $table.summaryMode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get scaleFactor => $composableBuilder(
    column: $table.scaleFactor,
    builder: (column) => column,
  );

  GeneratedColumn<double> get hydrationPercent => $composableBuilder(
    column: $table.hydrationPercent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hydrationDiagnostic => $composableBuilder(
    column: $table.hydrationDiagnostic,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bakedMassGrams => $composableBuilder(
    column: $table.bakedMassGrams,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalMassGrams => $composableBuilder(
    column: $table.totalMassGrams,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get locationName => $composableBuilder(
    column: $table.locationName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoUrl =>
      $composableBuilder(column: $table.photoUrl, builder: (column) => column);

  GeneratedColumn<String> get photoPublicId => $composableBuilder(
    column: $table.photoPublicId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPhotoPath => $composableBuilder(
    column: $table.localPhotoPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPhotoThumbnailPath => $composableBuilder(
    column: $table.localPhotoThumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RecipesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipesTable,
          RecipeRow,
          $$RecipesTableFilterComposer,
          $$RecipesTableOrderingComposer,
          $$RecipesTableAnnotationComposer,
          $$RecipesTableCreateCompanionBuilder,
          $$RecipesTableUpdateCompanionBuilder,
          (RecipeRow, BaseReferences<_$AppDatabase, $RecipesTable, RecipeRow>),
          RecipeRow,
          PrefetchHooks Function()
        > {
  $$RecipesTableTableManager(_$AppDatabase db, $RecipesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String?> collectionId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> ingredientsList = const Value.absent(),
                Value<String?> prefermentData = const Value.absent(),
                Value<String> yieldConfig = const Value.absent(),
                Value<String?> portioningConfig = const Value.absent(),
                Value<String?> summaryRows = const Value.absent(),
                Value<String?> summaryMode = const Value.absent(),
                Value<double> scaleFactor = const Value.absent(),
                Value<double?> hydrationPercent = const Value.absent(),
                Value<String?> hydrationDiagnostic = const Value.absent(),
                Value<double?> bakedMassGrams = const Value.absent(),
                Value<double> totalMassGrams = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<String?> locationName = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<String?> photoPublicId = const Value.absent(),
                Value<String?> localPhotoPath = const Value.absent(),
                Value<String?> localPhotoThumbnailPath = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipesCompanion(
                id: id,
                userId: userId,
                collectionId: collectionId,
                title: title,
                notes: notes,
                mode: mode,
                ingredientsList: ingredientsList,
                prefermentData: prefermentData,
                yieldConfig: yieldConfig,
                portioningConfig: portioningConfig,
                summaryRows: summaryRows,
                summaryMode: summaryMode,
                scaleFactor: scaleFactor,
                hydrationPercent: hydrationPercent,
                hydrationDiagnostic: hydrationDiagnostic,
                bakedMassGrams: bakedMassGrams,
                totalMassGrams: totalMassGrams,
                latitude: latitude,
                longitude: longitude,
                locationName: locationName,
                photoUrl: photoUrl,
                photoPublicId: photoPublicId,
                localPhotoPath: localPhotoPath,
                localPhotoThumbnailPath: localPhotoThumbnailPath,
                syncStatus: syncStatus,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                Value<String?> collectionId = const Value.absent(),
                required String title,
                Value<String?> notes = const Value.absent(),
                required String mode,
                required String ingredientsList,
                Value<String?> prefermentData = const Value.absent(),
                required String yieldConfig,
                Value<String?> portioningConfig = const Value.absent(),
                Value<String?> summaryRows = const Value.absent(),
                Value<String?> summaryMode = const Value.absent(),
                Value<double> scaleFactor = const Value.absent(),
                Value<double?> hydrationPercent = const Value.absent(),
                Value<String?> hydrationDiagnostic = const Value.absent(),
                Value<double?> bakedMassGrams = const Value.absent(),
                required double totalMassGrams,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<String?> locationName = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<String?> photoPublicId = const Value.absent(),
                Value<String?> localPhotoPath = const Value.absent(),
                Value<String?> localPhotoThumbnailPath = const Value.absent(),
                required String syncStatus,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => RecipesCompanion.insert(
                id: id,
                userId: userId,
                collectionId: collectionId,
                title: title,
                notes: notes,
                mode: mode,
                ingredientsList: ingredientsList,
                prefermentData: prefermentData,
                yieldConfig: yieldConfig,
                portioningConfig: portioningConfig,
                summaryRows: summaryRows,
                summaryMode: summaryMode,
                scaleFactor: scaleFactor,
                hydrationPercent: hydrationPercent,
                hydrationDiagnostic: hydrationDiagnostic,
                bakedMassGrams: bakedMassGrams,
                totalMassGrams: totalMassGrams,
                latitude: latitude,
                longitude: longitude,
                locationName: locationName,
                photoUrl: photoUrl,
                photoPublicId: photoPublicId,
                localPhotoPath: localPhotoPath,
                localPhotoThumbnailPath: localPhotoThumbnailPath,
                syncStatus: syncStatus,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipesTable, RecipeRow>(table),
                  BaseReferences<_$AppDatabase, $RecipesTable, RecipeRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecipesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipesTable,
      RecipeRow,
      $$RecipesTableFilterComposer,
      $$RecipesTableOrderingComposer,
      $$RecipesTableAnnotationComposer,
      $$RecipesTableCreateCompanionBuilder,
      $$RecipesTableUpdateCompanionBuilder,
      (RecipeRow, BaseReferences<_$AppDatabase, $RecipesTable, RecipeRow>),
      RecipeRow,
      PrefetchHooks Function()
    >;
typedef $$CalculationCacheTableCreateCompanionBuilder =
    CalculationCacheCompanion Function({
      required String id,
      required DateTime timestamp,
      required String mode,
      required String inputSnapshotJson,
      required String resultSnapshotJson,
      Value<int> rowid,
    });
typedef $$CalculationCacheTableUpdateCompanionBuilder =
    CalculationCacheCompanion Function({
      Value<String> id,
      Value<DateTime> timestamp,
      Value<String> mode,
      Value<String> inputSnapshotJson,
      Value<String> resultSnapshotJson,
      Value<int> rowid,
    });

class $$CalculationCacheTableFilterComposer
    extends Composer<_$AppDatabase, $CalculationCacheTable> {
  $$CalculationCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inputSnapshotJson => $composableBuilder(
    column: $table.inputSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultSnapshotJson => $composableBuilder(
    column: $table.resultSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CalculationCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $CalculationCacheTable> {
  $$CalculationCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputSnapshotJson => $composableBuilder(
    column: $table.inputSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultSnapshotJson => $composableBuilder(
    column: $table.resultSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalculationCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalculationCacheTable> {
  $$CalculationCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get inputSnapshotJson => $composableBuilder(
    column: $table.inputSnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resultSnapshotJson => $composableBuilder(
    column: $table.resultSnapshotJson,
    builder: (column) => column,
  );
}

class $$CalculationCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalculationCacheTable,
          CalculationCacheData,
          $$CalculationCacheTableFilterComposer,
          $$CalculationCacheTableOrderingComposer,
          $$CalculationCacheTableAnnotationComposer,
          $$CalculationCacheTableCreateCompanionBuilder,
          $$CalculationCacheTableUpdateCompanionBuilder,
          (
            CalculationCacheData,
            BaseReferences<
              _$AppDatabase,
              $CalculationCacheTable,
              CalculationCacheData
            >,
          ),
          CalculationCacheData,
          PrefetchHooks Function()
        > {
  $$CalculationCacheTableTableManager(
    _$AppDatabase db,
    $CalculationCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalculationCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalculationCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalculationCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> inputSnapshotJson = const Value.absent(),
                Value<String> resultSnapshotJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalculationCacheCompanion(
                id: id,
                timestamp: timestamp,
                mode: mode,
                inputSnapshotJson: inputSnapshotJson,
                resultSnapshotJson: resultSnapshotJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime timestamp,
                required String mode,
                required String inputSnapshotJson,
                required String resultSnapshotJson,
                Value<int> rowid = const Value.absent(),
              }) => CalculationCacheCompanion.insert(
                id: id,
                timestamp: timestamp,
                mode: mode,
                inputSnapshotJson: inputSnapshotJson,
                resultSnapshotJson: resultSnapshotJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CalculationCacheTable, CalculationCacheData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CalculationCacheTable,
                    CalculationCacheData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalculationCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalculationCacheTable,
      CalculationCacheData,
      $$CalculationCacheTableFilterComposer,
      $$CalculationCacheTableOrderingComposer,
      $$CalculationCacheTableAnnotationComposer,
      $$CalculationCacheTableCreateCompanionBuilder,
      $$CalculationCacheTableUpdateCompanionBuilder,
      (
        CalculationCacheData,
        BaseReferences<
          _$AppDatabase,
          $CalculationCacheTable,
          CalculationCacheData
        >,
      ),
      CalculationCacheData,
      PrefetchHooks Function()
    >;
typedef $$PendingCloudinaryDeletionsTableCreateCompanionBuilder =
    PendingCloudinaryDeletionsCompanion Function({
      required String id,
      required String publicId,
      Value<int> attempts,
      Value<String?> lastError,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PendingCloudinaryDeletionsTableUpdateCompanionBuilder =
    PendingCloudinaryDeletionsCompanion Function({
      Value<String> id,
      Value<String> publicId,
      Value<int> attempts,
      Value<String?> lastError,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PendingCloudinaryDeletionsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingCloudinaryDeletionsTable> {
  $$PendingCloudinaryDeletionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicId => $composableBuilder(
    column: $table.publicId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingCloudinaryDeletionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingCloudinaryDeletionsTable> {
  $$PendingCloudinaryDeletionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicId => $composableBuilder(
    column: $table.publicId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingCloudinaryDeletionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingCloudinaryDeletionsTable> {
  $$PendingCloudinaryDeletionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get publicId =>
      $composableBuilder(column: $table.publicId, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PendingCloudinaryDeletionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingCloudinaryDeletionsTable,
          PendingCloudinaryDeletion,
          $$PendingCloudinaryDeletionsTableFilterComposer,
          $$PendingCloudinaryDeletionsTableOrderingComposer,
          $$PendingCloudinaryDeletionsTableAnnotationComposer,
          $$PendingCloudinaryDeletionsTableCreateCompanionBuilder,
          $$PendingCloudinaryDeletionsTableUpdateCompanionBuilder,
          (
            PendingCloudinaryDeletion,
            BaseReferences<
              _$AppDatabase,
              $PendingCloudinaryDeletionsTable,
              PendingCloudinaryDeletion
            >,
          ),
          PendingCloudinaryDeletion,
          PrefetchHooks Function()
        > {
  $$PendingCloudinaryDeletionsTableTableManager(
    _$AppDatabase db,
    $PendingCloudinaryDeletionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingCloudinaryDeletionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$PendingCloudinaryDeletionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PendingCloudinaryDeletionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> publicId = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingCloudinaryDeletionsCompanion(
                id: id,
                publicId: publicId,
                attempts: attempts,
                lastError: lastError,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String publicId,
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PendingCloudinaryDeletionsCompanion.insert(
                id: id,
                publicId: publicId,
                attempts: attempts,
                lastError: lastError,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $PendingCloudinaryDeletionsTable,
                    PendingCloudinaryDeletion
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PendingCloudinaryDeletionsTable,
                    PendingCloudinaryDeletion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingCloudinaryDeletionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingCloudinaryDeletionsTable,
      PendingCloudinaryDeletion,
      $$PendingCloudinaryDeletionsTableFilterComposer,
      $$PendingCloudinaryDeletionsTableOrderingComposer,
      $$PendingCloudinaryDeletionsTableAnnotationComposer,
      $$PendingCloudinaryDeletionsTableCreateCompanionBuilder,
      $$PendingCloudinaryDeletionsTableUpdateCompanionBuilder,
      (
        PendingCloudinaryDeletion,
        BaseReferences<
          _$AppDatabase,
          $PendingCloudinaryDeletionsTable,
          PendingCloudinaryDeletion
        >,
      ),
      PendingCloudinaryDeletion,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$BreadCollectionsTableTableManager get breadCollections =>
      $$BreadCollectionsTableTableManager(_db, _db.breadCollections);
  $$RecipesTableTableManager get recipes =>
      $$RecipesTableTableManager(_db, _db.recipes);
  $$CalculationCacheTableTableManager get calculationCache =>
      $$CalculationCacheTableTableManager(_db, _db.calculationCache);
  $$PendingCloudinaryDeletionsTableTableManager
  get pendingCloudinaryDeletions =>
      $$PendingCloudinaryDeletionsTableTableManager(
        _db,
        _db.pendingCloudinaryDeletions,
      );
}
