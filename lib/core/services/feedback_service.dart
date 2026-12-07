import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Restrained 3-tier tactile + audio feedback facade:
/// - Tier 1 (silent): visual only
/// - Tier 2 (tactile): [selection], [tap], [success], [error]
/// - Tier 3 (tactile + audio): [notification], [celebrate]
abstract final class CleverFeedback {
  static const String prefsKey = 'sound_effects_enabled';
  static const Duration _cooldown = Duration(milliseconds: 80);

  static const String _pingAsset = 'audio/notification_ping.wav';
  static const String _chimeAsset = 'audio/success_chime.wav';

  static bool soundEnabled = true;
  static DateTime? _lastSoundAt;
  static bool _contextConfigured = false;
  static AudioPlayer? _pingPlayer;
  static AudioPlayer? _chimePlayer;

  @visibleForTesting
  static void Function(String cueName)? debugPlaySoundOverride;

  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      soundEnabled = prefs.getBool(prefsKey) ?? true;
    } catch (_) {
      soundEnabled = true;
    }
  }

  static Future<void> setSoundEnabled(bool enabled) async {
    soundEnabled = enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(prefsKey, enabled);
    } catch (_) {}
  }

  /// Light tactile click for switches, tabs, pills, and slide snaps (no audio).
  static void selection() {
    _safeHaptic(HapticFeedback.selectionClick);
  }

  /// Subtle press impact for primary CTAs and FAB toggles (no audio).
  static void tap() {
    _safeHaptic(HapticFeedback.lightImpact);
  }

  /// Tactile confirmation for routine save/sync toasts (no audio).
  static void success() {
    _safeHaptic(HapticFeedback.lightImpact);
  }

  /// Tactile alert for error and warning toasts (no audio).
  static void error() {
    _safeHaptic(HapticFeedback.heavyImpact);
  }

  /// In-app notification arrival: light haptic + gentle bell ping.
  static void notification() {
    _safeHaptic(HapticFeedback.lightImpact);
    _playCue('notification_ping', _pingAsset, isChime: false);
  }

  /// Rare milestone cue (CV exported, Pro pass activated, major completion):
  /// medium haptic + warm ascending chime.
  static void celebrate() {
    _safeHaptic(HapticFeedback.mediumImpact);
    _playCue('success_chime', _chimeAsset, isChime: true);
  }

  static void _safeHaptic(Future<void> Function() fn) {
    try {
      unawaited(fn().catchError((_) {}));
    } catch (_) {}
  }

  static void _playCue(
    String cueName,
    String assetPath, {
    required bool isChime,
  }) {
    if (!soundEnabled) return;

    final now = clock();
    if (_lastSoundAt != null && now.difference(_lastSoundAt!) < _cooldown) {
      return;
    }
    _lastSoundAt = now;

    final override = debugPlaySoundOverride;
    if (override != null) {
      override(cueName);
      return;
    }

    unawaited(_playNative(assetPath, isChime: isChime));
  }

  static Future<void> _playNative(
    String assetPath, {
    required bool isChime,
  }) async {
    try {
      if (!_contextConfigured) {
        _contextConfigured = true;
        final ctx = AudioContextConfig(
          focus: AudioContextConfigFocus.mixWithOthers,
          respectSilence: true,
        ).build();
        await AudioPlayer.global.setAudioContext(ctx);
      }

      final player = isChime
          ? (_chimePlayer ??= AudioPlayer()
              ..setPlayerMode(PlayerMode.lowLatency))
          : (_pingPlayer ??= AudioPlayer()
              ..setPlayerMode(PlayerMode.lowLatency));

      await player.stop();
      await player.play(AssetSource(assetPath), volume: 0.75);
    } catch (_) {
      // Widget tests or headless environments without native audio plugins
      // fail silently.
    }
  }

  @visibleForTesting
  static void resetForTesting() {
    soundEnabled = true;
    _lastSoundAt = null;
    debugPlaySoundOverride = null;
    clock = DateTime.now;
  }
}
