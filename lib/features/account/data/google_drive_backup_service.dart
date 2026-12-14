import 'dart:io';
import 'dart:typed_data';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'firebase_auth_service.dart';

class DriveBackupFile {
  const DriveBackupFile({
    required this.id,
    required this.name,
    required this.sizeBytes,
    required this.modifiedTime,
  });

  final String id;
  final String name;
  final int sizeBytes;
  final DateTime? modifiedTime;
}

class GoogleDriveBackupService {
  GoogleDriveBackupService({required this.authService});

  static const _folderName = 'Backups Calculadora de Pan';
  static const _folderMimeType = 'application/vnd.google-apps.folder';
  static const _backupNamePattern = r'^backup_panaderia_\d{8}\.zip$';

  final FirebaseAuthService authService;

  Future<void> uploadBackup(
    String fileName,
    Uint8List bytes, {
    void Function(double progress)? onProgress,
  }) async {
    if (!RegExp(_backupNamePattern).hasMatch(fileName)) {
      throw ArgumentError.value(
        fileName,
        'fileName',
        'Nombre de respaldo inválido.',
      );
    }
    if (bytes.isEmpty) throw ArgumentError('El respaldo está vacío.');
    await _withDrive((api) async {
      final folderId = await _findFolderId(api, createIfMissing: true);
      if (folderId == null) {
        throw StateError('No se pudo crear la carpeta de respaldos en Drive.');
      }
      final matches = await api.files.list(
        q: "'$folderId' in parents and name = '$fileName' and trashed = false",
        pageSize: 10,
        spaces: 'drive',
        $fields: 'files(id,name)',
      );
      final existing = matches.files?.firstOrNull;
      final metadata = drive.File()
        ..name = fileName
        ..mimeType = 'application/zip'
        ..parents = existing == null ? [folderId] : null;
      onProgress?.call(0);
      final media = drive.Media(
        _progressStream(bytes, onProgress),
        bytes.length,
        contentType: 'application/zip',
      );
      if (existing?.id == null) {
        await api.files.create(
          metadata,
          uploadMedia: media,
          $fields: 'id,name,size,modifiedTime',
        );
      } else {
        await api.files.update(
          metadata,
          existing!.id!,
          uploadMedia: media,
          $fields: 'id,name,size,modifiedTime',
        );
      }
      onProgress?.call(1);
    });
  }

  Future<List<DriveBackupFile>> listBackups() => _withDrive((api) async {
    final folderId = await _findFolderId(api, createIfMissing: false);
    if (folderId == null) return const [];
    final response = await api.files.list(
      q:
          "'$folderId' in parents and name contains 'backup_panaderia_' and "
          "mimeType != '$_folderMimeType' and trashed = false",
      orderBy: 'modifiedTime desc',
      pageSize: 100,
      spaces: 'drive',
      $fields: 'files(id,name,size,modifiedTime)',
    );
    return (response.files ?? const <drive.File>[])
        .where(
          (file) =>
              file.id != null &&
              file.name != null &&
              RegExp(_backupNamePattern).hasMatch(file.name!),
        )
        .map(
          (file) => DriveBackupFile(
            id: file.id!,
            name: file.name!,
            sizeBytes: int.tryParse(file.size ?? '') ?? 0,
            modifiedTime: file.modifiedTime,
          ),
        )
        .toList();
  });

  Future<File> downloadBackupToCache(String fileId) async {
    final bytes = await _withDrive((api) async {
      final response = await api.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      );
      if (response is! drive.Media) {
        throw StateError('Google Drive no devolvió el archivo de respaldo.');
      }
      final builder = BytesBuilder(copy: false);
      await response.stream.forEach(builder.add);
      return builder.takeBytes();
    });
    final directory = await getTemporaryDirectory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}drive_backup_${const Uuid().v4()}.zip',
    );
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  Future<String?> _findFolderId(
    drive.DriveApi api, {
    required bool createIfMissing,
  }) async {
    final response = await api.files.list(
      q:
          "name = '$_folderName' and mimeType = '$_folderMimeType' and "
          'trashed = false',
      pageSize: 10,
      spaces: 'drive',
      $fields: 'files(id,name)',
    );
    final id = response.files?.firstOrNull?.id;
    if (id != null || !createIfMissing) return id;
    final folder = await api.files.create(
      drive.File()
        ..name = _folderName
        ..mimeType = _folderMimeType,
      $fields: 'id',
    );
    final folderId = folder.id;
    if (folderId == null) {
      throw StateError(
        'Google Drive no devolvió el ID de la carpeta de respaldo.',
      );
    }
    return folderId;
  }

  Future<T> _withDrive<T>(Future<T> Function(drive.DriveApi api) action) async {
    final headers = await authService.googleDriveAuthorizationHeaders();
    final client = _AuthorizedHttpClient(headers);
    try {
      return await action(drive.DriveApi(client));
    } finally {
      client.close();
    }
  }

  Stream<List<int>> _progressStream(
    Uint8List bytes,
    void Function(double progress)? onProgress,
  ) async* {
    const chunkSize = 64 * 1024;
    for (var offset = 0; offset < bytes.length; offset += chunkSize) {
      final end = (offset + chunkSize).clamp(0, bytes.length);
      yield Uint8List.sublistView(bytes, offset, end);
      onProgress?.call(end / bytes.length);
    }
  }
}

class _AuthorizedHttpClient extends http.BaseClient {
  _AuthorizedHttpClient(Map<String, String> headers)
    : _headers = headers,
      _inner = http.Client();

  final Map<String, String> _headers;
  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}
