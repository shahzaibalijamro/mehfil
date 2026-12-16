import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../constants/apis.dart';
import 'api_client.dart';

class CloudinaryUploadedAsset {
  final String url;
  final String publicId;

  const CloudinaryUploadedAsset({
    required this.url,
    required this.publicId,
  });

  Map<String, dynamic> toJson() => {
    'url': url,
    'publicId': publicId,
  };
}

class CloudinaryUploadService {
  CloudinaryUploadService._();

  static Future<CloudinaryUploadedAsset> uploadImage({
    required XFile file,
    required String purpose,
    String? eventId,
  }) async {
    final sigRes = await ApiClient.instance.post(
      APIENDPOINTS.uploadSignature,
      body: {
        'purpose': purpose,
        if (eventId != null && eventId.isNotEmpty) 'eventId': eventId,
      },
    );

    final sigData = sigRes['data'] as Map<String, dynamic>?;
    if (sigData == null) {
      throw const ApiException(500, 'Invalid upload signature response.');
    }

    final signature = sigData['signature'] as String;
    final timestamp = sigData['timestamp'].toString();
    final cloudName = sigData['cloudName'] as String;
    final apiKey = sigData['apiKey'] as String;
    final folder = sigData['folder'] as String;
    final allowedFormats = sigData['allowedFormats'] as String;
    final maxFileSizeBytes =
        (sigData['maxFileSizeBytes'] as num?)?.toInt() ?? (5 * 1024 * 1024);

    final bytes = await file.readAsBytes();
    if (bytes.length > maxFileSizeBytes) {
      final maxMb = (maxFileSizeBytes / (1024 * 1024)).toStringAsFixed(1);
      throw ApiException(
        400,
        'Image "${file.name}" exceeds the $maxMb MB upload limit.',
      );
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse(APIENDPOINTS.cloudinaryImageUpload(cloudName)),
    )
      ..fields['api_key'] = apiKey
      ..fields['timestamp'] = timestamp
      ..fields['signature'] = signature
      ..fields['folder'] = folder
      ..fields['allowed_formats'] = allowedFormats
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: file.name.isNotEmpty ? file.name : 'upload.jpg',
        ),
      );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 60),
    );
    final responseBody = await streamedResponse.stream.bytesToString();

    Map<String, dynamic> decoded = {};
    if (responseBody.isNotEmpty) {
      try {
        final raw = jsonDecode(responseBody);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        }
      } catch (_) {}
    }

    if (streamedResponse.statusCode < 200 ||
        streamedResponse.statusCode >= 300) {
      final errObj = decoded['error'];
      final message = errObj is Map<String, dynamic>
          ? (errObj['message'] as String? ?? 'Cloudinary upload failed.')
          : 'Cloudinary upload failed (${streamedResponse.statusCode}).';
      throw ApiException(streamedResponse.statusCode, message);
    }

    final secureUrl = decoded['secure_url'] as String?;
    final publicId = decoded['public_id'] as String?;
    if (secureUrl == null || publicId == null) {
      throw const ApiException(500, 'Cloudinary did not return an asset URL.');
    }

    return CloudinaryUploadedAsset(url: secureUrl, publicId: publicId);
  }
}
