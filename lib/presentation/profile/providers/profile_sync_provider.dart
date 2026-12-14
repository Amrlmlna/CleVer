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
  Future<void>? _cacheLoadFuture;
  Future<bool>? _inFlightFetch;
  String? _inFlightFetchUid;
  String? _lastFetchedUid;
  int _cacheVersion = 0;
  bool _isInitialized = false;
  static const String _syncKey = 'last_synced_profile_json';

  late final ApiProfileRepository _apiRepo;

  ProfileSyncManager(this._ref) {
    _apiRepo = _ref.read(apiProfileRepositoryProvider);
  }

  String? _currentUid() {
    final fromStream = _ref.read(authStateProvider).valueOrNull?.uid;
    if (fromStream != null) return fromStream;
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  bool _isAuthActiveFor(String uid) {
    final auth = _ref.read(authStateProvider);
    if (auth.hasValue) return auth.valueOrNull?.uid == uid;
    try {
      return FirebaseAuth.instance.currentUser?.uid == uid;
    } catch (_) {
      return true;
    }
  }

  Future<void> _ensureCacheLoaded() {
    if (_cacheVersion > 0) return Future.value();
    return _cacheLoadFuture ??= _loadLastSyncedCache().catchError((Object e) {
      _cacheLoadFuture = null;
      debugPrint("[SyncManager] Error loading sync cache: $e");
    });
  }

  void init() {
    if (_isInitialized) return;
    _isInitialized = true;

    unawaited(_ensureCacheLoaded());
    final initialUid = _currentUid();
    if (initialUid != null) {
      _lastFetchedUid = initialUid;
      unawaited(initialCloudFetch(initialUid));
    }

    _ref.listen(authStateProvider, (prev, next) {
      if (!next.hasValue) return;
      final user = next.valueOrNull;
      if (user == null) {
        _inFlightFetch = null;
        _inFlightFetchUid = null;
        _lastFetchedUid = null;
        return;
      }
      if (user.uid != _lastFetchedUid) {
        _lastFetchedUid = user.uid;
        unawaited(initialCloudFetch(user.uid));
      }
    });

    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _heartbeat(),
    );
  }

  Future<void> _loadLastSyncedCache() async {
    final startVersion = _cacheVersion;
    final prefs = await SharedPreferences.getInstance();
    if (_cacheVersion != startVersion) return;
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
    _cacheVersion++;
    _lastSyncedProfile = profile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_syncKey, jsonEncode(profile.toJson()));
  }

  Future<bool> initialCloudFetch(String uid) {
    if (_inFlightFetch != null && _inFlightFetchUid == uid) {
      return _inFlightFetch!;
    }
    _inFlightFetchUid = uid;
    late final Future<bool> run;
    run = _runInitialCloudFetch(uid).whenComplete(() {
      if (identical(_inFlightFetch, run)) {
        _inFlightFetch = null;
        _inFlightFetchUid = null;
      }
    });
    _inFlightFetch = run;
    return run;
  }

  Future<bool> _runInitialCloudFetch(String uid) async {
    try {
      final cloudProfile = await _apiRepo.getProfile(uid);
      if (!_isAuthActiveFor(uid)) return false;
      if (cloudProfile != null) {
        await _ref
            .read(masterProfileProvider.notifier)
            .mergeProfile(cloudProfile);
        await _updateLastSyncedCache(cloudProfile);
        final merged = _ref.read(masterProfileProvider);
        if (merged != null && merged != cloudProfile && _isAuthActiveFor(uid)) {
          await syncProfileNow();
        }
      }
      _lastFetchedUid = uid;
      return true;
    } catch (e) {
      if (_lastFetchedUid == uid) _lastFetchedUid = null;
      debugPrint("[SyncManager] Initial fetch error: $e");
      return false;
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
    await _ensureCacheLoaded();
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
    _cacheVersion++;
    _lastSyncedProfile = null;
    _cacheLoadFuture = null;
    _inFlightFetch = null;
    _inFlightFetchUid = null;
    _lastFetchedUid = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_syncKey);
  }

  void dispose() {
    _heartbeatTimer?.cancel();
  }
}
