import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/api_completed_cv_repository.dart';
import '../../../domain/entities/completed_cv.dart';
import '../../auth/providers/auth_state_provider.dart';
import 'completed_cv_provider.dart';

final apiCompletedCVRepositoryProvider = Provider<ApiCompletedCVRepository>((
  ref,
) {
  return ApiCompletedCVRepository();
});

final completedCVSyncProvider = Provider<CompletedCVSyncManager>((ref) {
  return CompletedCVSyncManager(ref);
});

class CompletedCVSyncManager {
  final Ref _ref;
  late final ApiCompletedCVRepository _apiRepo;
  bool _isInitialized = false;
  Future<bool>? _inFlightFetch;
  String? _inFlightFetchUid;
  String? _lastFetchedUid;

  CompletedCVSyncManager(this._ref) {
    _apiRepo = _ref.read(apiCompletedCVRepositoryProvider);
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

  void init() {
    if (_isInitialized) return;
    _isInitialized = true;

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
      final cloudCVs = await _apiRepo.getCompletedCVs(uid);
      if (!_isAuthActiveFor(uid)) return false;
      if (cloudCVs.isNotEmpty) {
        await _ref.read(authStateProvider.future);
        if (!_isAuthActiveFor(uid)) return false;
        await _ref.read(completedCVProvider.notifier).mergeRemoteCVs(cloudCVs);
      }
      _lastFetchedUid = uid;
      return true;
    } catch (e) {
      if (_lastFetchedUid == uid) _lastFetchedUid = null;
      debugPrint("[CompletedCVSync] Initial fetch error: $e");
      return false;
    }
  }

  void clearLocalCache() {
    _inFlightFetch = null;
    _inFlightFetchUid = null;
    _lastFetchedUid = null;
  }

  Future<void> refresh() async {
    final uid = _currentUid();
    if (uid != null) await initialCloudFetch(uid);
  }

  Future<void> syncCVNow(CompletedCV cv) async {
    final uid = _currentUid();
    if (uid == null) return;

    try {
      await _apiRepo.saveCompletedCV(uid, cv);
    } catch (e) {
      debugPrint("[CompletedCVSync] Sync error for CV ${cv.id}: $e");
      rethrow;
    }
  }

  Future<void> deleteCV(String cvId) async {
    final uid = _currentUid();
    if (uid == null) return;

    try {
      await _apiRepo.deleteCompletedCV(uid, cvId);
    } catch (e) {
      debugPrint("[CompletedCVSync] Delete error for CV $cvId: $e");
    }
  }
}
