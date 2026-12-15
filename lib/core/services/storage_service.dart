import 'dart:convert';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';

class StorageService {
  static const _requestTimeout = Duration(seconds: 30);
  static String profilePhotoCacheKey(String uid) => 'profile_photo_$uid';

  /// Clears both disk and in-memory ImageCache for the user's profile photo.
  /// Works around `CachedNetworkImage.evictFromCache` omitting `cacheKey`
  /// when evicting Flutter's in-memory `ImageCache`.
  static Future<void> evictProfilePhotoCache(
    String uid, {
    String? oldUrl,
    String? newUrl,
  }) async {
    final cacheKey = profilePhotoCacheKey(uid);
    try {
      await CachedNetworkImageProvider.defaultCacheManager.removeFile(cacheKey);
    } catch (_) {}
    try {
      final keyedUrl = (newUrl != null && newUrl.isNotEmpty)
          ? newUrl
          : (oldUrl ?? '');
      await CachedNetworkImageProvider(keyedUrl, cacheKey: cacheKey).evict();
    } catch (_) {}
    for (final url in [oldUrl, newUrl]) {
      if (url == null || url.isEmpty) continue;
      try {
        await CachedNetworkImageProvider(url).evict();
      } catch (_) {}
    }
  }

  static String get _uploadUrl => '${ApiConfig.baseUrl}/user/photo';

  Future<String?> uploadProfilePhoto(File file, String userId) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl));

      final headers = await ApiConfig.getAuthHeaders();
      headers.remove('Content-Type');
      request.headers.addAll(headers);

      final extension = file.path.split('.').last.toLowerCase();
      final mimeSubType =
          (extension == 'png' || extension == 'webp' || extension == 'gif')
          ? extension
          : 'jpeg';

      final multipartFile = await http.MultipartFile.fromPath(
        'photo',
        file.path,
        filename: 'profile.$extension',
        contentType: MediaType('image', mimeSubType),
      );

      request.files.add(multipartFile);

      final streamedResponse = await request.send().timeout(_requestTimeout);
      final response = await http.Response.fromStream(
        streamedResponse,
      ).timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final downloadUrl = data['photoUrl'];
        debugPrint('Profile photo uploaded via backend: $downloadUrl');
        return downloadUrl;
      } else {
        debugPrint(
          'Failed to upload photo via backend: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Error uploading profile photo via backend: $e');
      return null;
    }
  }

  static String get _cvUploadUrl => '${ApiConfig.baseUrl}/cv/upload';

  Future<Map<String, String?>?> uploadCompletedCV(File file) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(_cvUploadUrl));

      final headers = await ApiConfig.getAuthHeaders();
      headers.remove('Content-Type');
      request.headers.addAll(headers);

      final multipartFile = await http.MultipartFile.fromPath(
        'pdf',
        file.path,
        filename: file.path.split('/').last,
        contentType: MediaType('application', 'pdf'),
      );

      request.files.add(multipartFile);

      final streamedResponse = await request.send().timeout(_requestTimeout);
      final response = await http.Response.fromStream(
        streamedResponse,
      ).timeout(_requestTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'pdfUrl': data['pdfUrl'] as String?,
          'remotePath': data['remotePath'] as String?,
        };
      } else {
        debugPrint(
          'Failed to upload CV: ${response.statusCode} - ${response.body}',
        );
        return null;
      }
    } catch (e) {
      debugPrint('Error uploading CV: $e');
      return null;
    }
  }

  Future<String?> getFreshProfilePhotoUrl() async {
    try {
      final headers = await ApiConfig.getAuthHeaders();
      final response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/user/photo/url'), headers: headers)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['photoUrl'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('[StorageService] Failed refreshing profile photo URL: $e');
      return null;
    }
  }

  Future<void> deleteProfilePhoto(String userId) async {
    try {
      final headers = await ApiConfig.getAuthHeaders();
      final response = await http
          .delete(
            Uri.parse('${ApiConfig.baseUrl}/user/photo'),
            headers: headers,
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 200) {
        debugPrint('[StorageService] Profile photo deleted successfully');
      } else {
        debugPrint(
          '[StorageService] Failed to delete photo: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('[StorageService] Error deleting profile photo: $e');
    }
  }
}
