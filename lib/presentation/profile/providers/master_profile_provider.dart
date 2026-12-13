import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../domain/entities/user_profile.dart';
import '../../../domain/utils/profile_merger.dart';

final masterProfileProvider =
    StateNotifierProvider<MasterProfileNotifier, UserProfile?>((ref) {
      return MasterProfileNotifier();
    });

class MasterProfileNotifier extends StateNotifier<UserProfile?> {
  late Future<void> _initFuture;

  MasterProfileNotifier({UserProfile? initialState}) : super(initialState) {
    _initFuture = loadProfile();
  }

  static const String _key = 'master_profile_data';

  Future<void> saveProfile(UserProfile profile) async {
    await _initFuture;
    state = profile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(profile.toJson()));
  }

  Future<void> updateProfile(UserProfile? Function(UserProfile?) edit) async {
    await _initFuture;
    final prefs = await SharedPreferences.getInstance();
    final previous = state;
    final profile = edit(previous);
    if (profile == null || profile == previous) return;
    state = profile;
    try {
      if (!await prefs.setString(_key, jsonEncode(profile.toJson()))) {
        throw StateError('Career Bank did not save');
      }
    } catch (_) {
      if (mounted && identical(state, profile)) state = previous;
      rethrow;
    }
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString != null) {
      state = UserProfile.fromJson(jsonDecode(jsonString));
    } else {
      state = null;
    }
  }

  Future<bool> mergeProfile(UserProfile newProfile) async {
    await _initFuture;
    if (state == null) {
      await saveProfile(newProfile);
      return true;
    }

    final current = state!;
    final mergedProfile = ProfileMerger.merge(current, newProfile);

    if (mergedProfile != current) {
      await saveProfile(mergedProfile);
      return true;
    }

    return false;
  }

  Future<void> clearProfile() async {
    await _initFuture;
    state = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
