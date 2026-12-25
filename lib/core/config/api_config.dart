import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/device_id_service.dart';

class ApiConfig {
  static String get baseUrl {
    final url = dotenv.env['BASE_URL'];
    if (url == null || url.isEmpty) {
      return 'http://10.0.2.2:8080/api';
    }
    return url.endsWith('/api') ? url : '$url/api';
  }

  static Future<Map<String, String>> getAuthHeaders({
    Future<String?> Function()? tokenProvider,
    Future<String> Function()? deviceIdProvider,
  }) async {
    String? token;
    try {
      token = await (tokenProvider != null
          ? tokenProvider()
          : FirebaseAuth.instance.currentUser?.getIdToken());
    } catch (_) {}

    String? deviceId;
    String? deviceIdVersion;
    try {
      if (deviceIdProvider != null) {
        deviceId = await deviceIdProvider();
      } else {
        final identity = await DeviceIdService.getDeviceIdentity();
        deviceId = identity?.id;
        deviceIdVersion = identity?.version.toString();
      }
    } catch (_) {}

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
      if (deviceId != null) 'X-Device-Id': deviceId,
      if (deviceIdVersion != null) 'X-Device-Id-Version': deviceIdVersion,
    };
  }
}
