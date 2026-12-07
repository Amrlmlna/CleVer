import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/repositories/api_profile_repository.dart';
import '../../../domain/entities/user_profile.dart';
import '../../auth/providers/auth_state_provider.dart';
import 'profile_provider.dart';

final apiProfileRepositoryProvider = Provider<ApiProfileRepository>((ref) {
  return ApiProfileRepository();
});

final profileSyncProvider = Provider<ProfileSyncManager>((ref) {
  final manager = ProfileSyncManager(ref);
  ref.onDispose(manager.dispose);
  return manager;
});

class ProfileSyncManager {
  final Ref _ref;
  Timer? _heartbeatTimer;
  UserProfile? _lastSyncedProfile;
  bool _isInitialized = false;
  static const String _syncKey = 'last_synced_profile_json';

  late final ApiProfileRepository _apiRepo;

  ProfileSyncManager(this._ref) {
    _apiRepo = _ref.read(apiProfileRepositoryProvider);
  }

  String? _currentUid() {
    final fromStream = _ref.read(authStateProvider).value?.uid;
    if (fromStream != null) return fromStream;
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  void init() {
    if (_isInitialized) return;
    _isInitialized = true;

    final initialUid = _currentUid();
    if (initialUid != null) {
      unawaited(initialCloudFetch(initialUid));
    }

    _ref.listen(authStateProvider, (prev, next) {
      final user = next.value;
      if (user != null && (prev == null || prev.value == null)) {
        unawaited(initialCloudFetch(user.uid));
      }
    });

    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _heartbeat(),
    );

    _loadLastSyncedCache();
  }

  Future<void> _loadLastSyncedCache() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_syncKey);
    if (json != null) {
      try {
        _lastSyncedProfile = UserProfile.fromJson(jsonDecode(json));
      } catch (e) {
        debugPrint("[SyncManager] Error loading sync cache: $e");
      }
    }
  }

  Future<void> _updateLastSyncedCache(UserProfile profile) async {
    _lastSyncedProfile = profile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_syncKey, jsonEncode(profile.toJson()));
  }

  Future<void> initialCloudFetch(String uid) async {
    try {
      final cloudProfile = await _apiRepo.getProfile(uid);
      if (cloudProfile != null) {
        await _ref
            .read(masterProfileProvider.notifier)
            .mergeProfile(cloudProfile);
        await _updateLastSyncedCache(cloudProfile);
        final merged = _ref.read(masterProfileProvider);
        if (merged != null && merged != cloudProfile) {
          await syncProfileNow();
        }
      }
    } catch (e) {
      debugPrint("[SyncManager] Initial fetch error: $e");
    }
  }

  Future<void> _heartbeat() async {
    try {
      await syncProfileNow();
    } catch (e) {
      debugPrint("[SyncManager] Heartbeat error: $e");
    }
  }

  Future<void> syncProfileNow() async {
    final currentProfile = _ref.read(masterProfileProvider);
    final uid = _currentUid();

    if (currentProfile == null || uid == null) return;

    if (currentProfile != _lastSyncedProfile) {
      try {
        await _apiRepo.saveProfile(uid, currentProfile);
        await _updateLastSyncedCache(currentProfile);
      } catch (e) {
        debugPrint("[SyncManager] Sync error: $e");
        rethrow;
      }
    }
  }

  Future<void> clearLocalCache() async {
    _lastSyncedProfile = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_syncKey);
  }

  void dispose() {
    _heartbeatTimer?.cancel();
  }
}
