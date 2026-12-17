import 'dart:async';
import 'dart:convert';
import 'package:collection/collection.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/repositories/api_draft_repository.dart';
import '../../../domain/entities/cv_data.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../providers/draft_provider.dart';

final apiDraftRepositoryProvider = Provider<ApiDraftRepository>((ref) {
  return ApiDraftRepository();
});

final draftSyncProvider = Provider<DraftSyncManager>((ref) {
  final manager = DraftSyncManager(ref);
  ref.onDispose(manager.dispose);
  return manager;
});

class DraftSyncManager {
  final Ref _ref;
  Timer? _heartbeatTimer;
  List<CVData>? _lastSyncedDrafts;
  Future<void>? _cacheLoadFuture;
  Future<bool>? _inFlightFetch;
  String? _inFlightFetchUid;
  String? _lastFetchedUid;
  int _cacheVersion = 0;
  bool _isSyncing = false;
  static const String _syncKey = 'last_synced_drafts_json';

  late final ApiDraftRepository _apiRepo;

  DraftSyncManager(this._ref) {
    _apiRepo = _ref.read(apiDraftRepositoryProvider);
  }

  bool _isInitialized = false;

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
      debugPrint("[DraftSyncManager] Error loading sync cache: $e");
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
    final jsonString = prefs.getString(_syncKey);
    if (jsonString != null) {
      try {
        final List<dynamic> decoded = jsonDecode(jsonString);
        _lastSyncedDrafts = decoded.map((e) => CVData.fromJson(e)).toList();
      } catch (e) {
        debugPrint("[DraftSyncManager] Error loading sync cache: $e");
      }
    }
  }

  Future<void> _updateLastSyncedCache(List<CVData> drafts) async {
    _cacheVersion++;
    _lastSyncedDrafts = List.from(drafts);
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(
      drafts.map((e) => e.toJson()).toList(),
    );
    await prefs.setString(_syncKey, encodedData);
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
      final cloudDrafts = await _apiRepo.getDrafts(uid);
      if (!_isAuthActiveFor(uid)) return false;
      final localDrafts = await _ref.read(draftRepositoryProvider).getDrafts();
      if (!_isAuthActiveFor(uid)) return false;

      if (cloudDrafts.isEmpty && localDrafts.isEmpty) {
        _lastFetchedUid = uid;
        return true;
      }

      final Map<String, CVData> mergedMap = {};
      for (var d in localDrafts) {
        mergedMap[d.id] = d;
      }

      for (var cloudDraft in cloudDrafts) {
        final existing = mergedMap[cloudDraft.id];
        if (existing != null) {
          if (cloudDraft.createdAt.isAfter(existing.createdAt)) {
            mergedMap[cloudDraft.id] = cloudDraft;
          }
        } else {
          mergedMap[cloudDraft.id] = cloudDraft;
        }
      }

      final sortedCloud = List<CVData>.from(cloudDrafts)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      final mergedList = mergedMap.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      await _ref.read(draftsProvider.notifier).saveAllDrafts(mergedList);

      // Record only what is actually in the cloud so local-only or newer
      // local drafts upload on the immediate heartbeat below.
      await _updateLastSyncedCache(sortedCloud);

      _lastFetchedUid = uid;
      if (!const DeepCollectionEquality().equals(mergedList, sortedCloud)) {
        return await _heartbeat();
      }
      return true;
    } catch (e) {
      if (_lastFetchedUid == uid) _lastFetchedUid = null;
      debugPrint("[DraftSyncManager] Initial fetch/merge error: $e");
      return false;
    }
  }

  Future<void> syncDraftNow(CVData draft) async {
    try {
      final uid = _currentUid();
      if (uid == null) return;
      await _ensureCacheLoaded();

      await _apiRepo.saveDraft(uid, draft);

      final updated = List<CVData>.from(_lastSyncedDrafts ?? const <CVData>[]);
      final existingIndex = updated.indexWhere((d) => d.id == draft.id);
      if (existingIndex != -1) {
        updated[existingIndex] = draft;
      } else {
        updated.insert(0, draft);
      }
      updated.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      await _updateLastSyncedCache(updated);
    } catch (e) {
      debugPrint("[DraftSyncManager] Immediate save error: $e");
    }
  }

  Future<void> deleteDraftNow(String draftId) async {
    final uid = _currentUid();
    if (uid == null) return;

    try {
      await _ensureCacheLoaded();
      await _apiRepo.deleteDraft(uid, draftId);

      // Update cache immediately to prevent heartbeat from re-syncing
      if (_lastSyncedDrafts != null) {
        _lastSyncedDrafts!.removeWhere((d) => d.id == draftId);
        await _updateLastSyncedCache(_lastSyncedDrafts!);
      }
    } catch (e) {
      debugPrint("[DraftSyncManager] Immediate delete error: $e");
    }
  }

  Future<void> deleteFolderNow(List<String> draftIds) async {
    final uid = _currentUid();
    if (uid == null) return;

    try {
      await _ensureCacheLoaded();
      for (final id in draftIds) {
        await _apiRepo.deleteDraft(uid, id);
      }

      // Update cache
      if (_lastSyncedDrafts != null) {
        final idSet = draftIds.toSet();
        _lastSyncedDrafts!.removeWhere((d) => idSet.contains(d.id));
        await _updateLastSyncedCache(_lastSyncedDrafts!);
      }
    } catch (e) {
      debugPrint("[DraftSyncManager] Immediate folder delete error: $e");
    }
  }

  Future<bool> _heartbeat() async {
    if (_isSyncing) return true;
    _isSyncing = true;
    try {
      await _ensureCacheLoaded();
      final draftsAsync = _ref.read(draftsProvider);
      final uid = _currentUid();

      if (uid == null) return true;

      final currentDrafts = draftsAsync.value;
      if (currentDrafts == null) return true;

      final previous = _lastSyncedDrafts;
      if (const DeepCollectionEquality().equals(currentDrafts, previous)) {
        return true;
      }

      final syncedById = {
        for (final draft in previous ?? const <CVData>[]) draft.id: draft,
      };
      final currentIds = currentDrafts.map((d) => d.id).toSet();
      for (final id in syncedById.keys) {
        if (!currentIds.contains(id)) await _apiRepo.deleteDraft(uid, id);
      }

      // Each PUT replaces a whole record, including edits from other devices.
      for (final draft in currentDrafts) {
        if (syncedById[draft.id] == draft) continue;
        await _apiRepo.saveDraft(uid, draft);
      }
      await _updateLastSyncedCache(currentDrafts);
      return true;
    } catch (e) {
      debugPrint("[DraftSyncManager] Heartbeat sync error: $e");
      return false;
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> clearLocalCache() async {
    _cacheVersion++;
    _lastSyncedDrafts = null;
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
