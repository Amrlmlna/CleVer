import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class DeviceIdentity {
  final String id;
  final int version;

  const DeviceIdentity({required this.id, required this.version});
}

/// Generates a stable, privacy-respecting v2 device fingerprint backed by:
/// - Android: `Settings.Secure.ANDROID_ID` (SSAID) — survives Clear Data,
///   uninstall/reinstall, and OS OTA updates.
/// - iOS: Keychain-stored UUID — survives uninstall/reinstall.
///
/// The raw identifier is SHA-256 hashed with a `v2:` namespace prefix so it
/// never leaves the device and never collides with legacy v1 hashes.
class DeviceIdService {
  static const MethodChannel _channel = MethodChannel(
    'com.clevermaster.app/device_id',
  );
  static const _legacyInvalidAndroidId = '9774d56d682e549c';
  static final _allZerosPattern = RegExp(r'^0+$');

  static DeviceIdentity? _cachedIdentity;
  static Future<DeviceIdentity?>? _inFlightIdentity;

  /// Returns a v2 [DeviceIdentity] when a valid platform-persistent ID is
  /// available, or `null` otherwise (never hashes a bogus constant).
  static Future<DeviceIdentity?> getDeviceIdentity() {
    if (_cachedIdentity != null) return Future.value(_cachedIdentity);
    final existing = _inFlightIdentity;
    if (existing != null) return existing;

    final future = _resolveIdentity();
    _inFlightIdentity = future;
    return future.whenComplete(() {
      if (identical(_inFlightIdentity, future)) {
        _inFlightIdentity = null;
      }
    });
  }

  /// Returns the hashed v2 device ID string, or `null` if unavailable.
  static Future<String?> getDeviceId() async {
    return (await getDeviceIdentity())?.id;
  }

  @visibleForTesting
  static void resetForTesting() {
    _cachedIdentity = null;
    _inFlightIdentity = null;
  }

  static Future<DeviceIdentity?> _resolveIdentity() async {
    try {
      final raw = await _channel.invokeMethod<String>('getPersistentId');
      final trimmed = raw?.trim();
      if (trimmed == null ||
          trimmed.length < 8 ||
          trimmed.toLowerCase() == _legacyInvalidAndroidId ||
          _allZerosPattern.hasMatch(trimmed)) {
        return null;
      }

      final hash = sha256.convert(utf8.encode('v2:$trimmed')).toString();
      final identity = DeviceIdentity(id: hash, version: 2);
      _cachedIdentity = identity;
      return identity;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
