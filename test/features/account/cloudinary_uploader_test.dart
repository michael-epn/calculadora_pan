import 'dart:convert';
import 'dart:io';

import 'package:calculadora_pan/features/account/data/cloudinary_uploader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  test('namespaces unsigned uploads under the Firebase user UID', () async {
    final directory = await Directory.systemTemp.createTemp('pan-upload-');
    final image = File('${directory.path}${Platform.pathSeparator}photo.jpg');
    await image.writeAsBytes([1, 2, 3]);
    final client = _CapturingHttpClient();
    final uploader = CloudinaryUploader(
      cloudName: 'cloud',
      uploadPreset: 'unsigned',
      client: client,
    );
    try {
      final uploaded = await uploader.upload(
        image.path,
        userId: 'firebase_uid',
      );
      final request = client.request! as http.MultipartRequest;

      expect(
        request.fields['public_id'],
        matches(RegExp(r'^panaderia_app/firebase_uid/[0-9a-f-]{36}$')),
      );
      expect(uploaded.publicId, 'panaderia_app/firebase_uid/photo-id');
    } finally {
      uploader.dispose();
      await directory.delete(recursive: true);
    }
  });
}

class _CapturingHttpClient extends http.BaseClient {
  http.BaseRequest? request;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    this.request = request;
    return http.StreamedResponse(
      Stream.value(
        utf8.encode(
          jsonEncode({
            'secure_url': 'https://res.cloudinary.com/cloud/photo.jpg',
            'public_id': 'panaderia_app/firebase_uid/photo-id',
          }),
        ),
      ),
      200,
    );
  }
}
