import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/feedback_service.dart';

class SoundEffectsNotifier extends Notifier<bool> {
  @override
  bool build() {
    unawaited(_hydrate());
    return CleverFeedback.soundEnabled;
  }

  Future<void> _hydrate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getBool(CleverFeedback.prefsKey);
      if (stored != null) {
        CleverFeedback.soundEnabled = stored;
        state = stored;
      }
    } catch (_) {}
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    await CleverFeedback.setSoundEnabled(enabled);
  }
}

final soundEffectsProvider = NotifierProvider<SoundEffectsNotifier, bool>(
  SoundEffectsNotifier.new,
);
