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

  CompletedCVSyncManager(this._ref) {
    _apiRepo = _ref.read(apiCompletedCVRepositoryProvider);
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
  }

  Future<bool> initialCloudFetch(String uid) async {
    try {
      final cloudCVs = await _apiRepo.getCompletedCVs(uid);
      if (cloudCVs.isNotEmpty) {
        await _ref.read(authStateProvider.future);
        if (_currentUid() != uid) return false;
        await _ref.read(completedCVProvider.notifier).mergeRemoteCVs(cloudCVs);
      }
      return true;
    } catch (e) {
      debugPrint("[CompletedCVSync] Initial fetch error: $e");
      return false;
    }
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
