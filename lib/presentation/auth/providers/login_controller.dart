import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../profile/providers/profile_sync_provider.dart';
import './auth_state_provider.dart';

class LoginController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> signInWithEmail(String email, String password) async {
    final link = ref.keepAlive();
    try {
      state = const AsyncLoading();

      final authRepo = ref.read(authRepositoryProvider);
      final syncManager = ref.read(profileSyncProvider);

      state = await AsyncValue.guard(() async {
        final user = await authRepo.signInWithEmailAndPassword(
          email.trim(),
          password,
        );

        if (user != null) {
          try {
            await syncManager.initialCloudFetch(user.uid);
          } catch (e) {
            debugPrint("Sync failed on login: $e");
          }
        }
      });

      return !state.hasError;
    } finally {
      link.close();
    }
  }

  Future<bool> signInWithGoogle() async {
    final link = ref.keepAlive();
    try {
      state = const AsyncLoading();

      final authRepo = ref.read(authRepositoryProvider);
      final syncManager = ref.read(profileSyncProvider);

      state = await AsyncValue.guard(() async {
        final user = await authRepo.signInWithGoogle();

        if (user != null) {
          try {
            await syncManager.initialCloudFetch(user.uid);
          } catch (e) {
            debugPrint("Sync failed on Google login: $e");
          }
        }
      });

      return !state.hasError;
    } finally {
      link.close();
    }
  }
}

final loginControllerProvider =
    AutoDisposeAsyncNotifierProvider<LoginController, void>(() {
      return LoginController();
    });
