import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class CloudinaryUpload {
  const CloudinaryUpload({required this.secureUrl, required this.publicId});

  final String secureUrl;
  final String publicId;
}

class CloudinaryUploader {
  CloudinaryUploader({
    required this.cloudName,
    required this.uploadPreset,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String cloudName;
  final String uploadPreset;
  final http.Client _client;

  bool get isConfigured => cloudName.isNotEmpty && uploadPreset.isNotEmpty;

  void dispose() => _client.close();

  Future<CloudinaryUpload> upload(
    String imagePath, {
    required String userId,
  }) async {
    if (!isConfigured) {
      throw Exception(
        'Configura CLOUDINARY_CLOUD_NAME y CLOUDINARY_UPLOAD_PRESET.',
      );
    }
    if (!RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(userId)) {
      throw ArgumentError.value(userId, 'userId', 'UID de Firebase inválido.');
    }
    final request =
        http.MultipartRequest(
            'POST',
            Uri.https('api.cloudinary.com', '/v1_1/$cloudName/image/upload'),
          )
          ..fields['upload_preset'] = uploadPreset
          ..fields['public_id'] = 'panaderia_app/$userId/${const Uuid().v4()}'
          ..files.add(await http.MultipartFile.fromPath('file', imagePath));
    final response = await _client
        .send(request)
        .timeout(const Duration(seconds: 30));
    final body = await response.stream.bytesToString();
    final payload = jsonDecode(body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = payload is Map ? payload['error'] : null;
      final message = error is Map ? error['message'] : null;
      throw HttpException(
        'Cloudinary rechazó la carga: ${message ?? response.statusCode}.',
      );
    }
    if (payload is! Map ||
        payload['secure_url'] is! String ||
        payload['public_id'] is! String) {
      throw const FormatException('Respuesta inválida de Cloudinary.');
    }
    return CloudinaryUpload(
      secureUrl: payload['secure_url']! as String,
      publicId: payload['public_id']! as String,
    );
  }
}
