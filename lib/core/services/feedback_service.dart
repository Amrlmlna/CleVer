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
  static const Duration _wheelTickCooldown = Duration(milliseconds: 45);

  static const String _pingAsset = 'audio/notification_ping.wav';
  static const String _chimeAsset = 'audio/success_chime.wav';
  static const String _wheelTickAsset = 'audio/wheel_tick.wav';

  static bool _soundEnabled = true;
  static bool get soundEnabled => _soundEnabled;

  static DateTime? _lastSoundAt;
  static DateTime? _lastWheelTickAt;
  static bool _contextConfigured = false;

  // ponytail: single app-lifetime AudioPlayer; _cooldown serializes cues.
  static AudioPlayer? _player;

  @visibleForTesting
  static void Function(String cueName)? debugPlaySoundOverride;

  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  static void hydrateSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  static Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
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
  static void success() => tap();

  /// Tactile alert for error and warning toasts (no audio).
  static void error() {
    _safeHaptic(HapticFeedback.heavyImpact);
  }

  /// In-app notification arrival: light haptic + gentle bell ping.
  static void notification() {
    _safeHaptic(HapticFeedback.lightImpact);
    _playCue('notification_ping', _pingAsset);
  }

  /// Rare milestone cue (CV exported, Pro pass activated, major completion):
  /// medium haptic + warm ascending chime.
  static void celebrate() {
    _safeHaptic(HapticFeedback.mediumImpact);
    _playCue('success_chime', _chimeAsset);
  }

  /// Rapid spin-wheel peg tick with dedicated shorter cooldown so ticks remain
  /// crisp during fast spin deceleration without blocking other cues.
  static void wheelTick({bool heavy = false}) {
    _safeHaptic(
      heavy ? HapticFeedback.lightImpact : HapticFeedback.selectionClick,
    );
    if (!_soundEnabled) return;

    final now = clock();
    if (_lastWheelTickAt != null &&
        now.difference(_lastWheelTickAt!) < _wheelTickCooldown) {
      return;
    }
    _lastWheelTickAt = now;

    final override = debugPlaySoundOverride;
    if (override != null) {
      override('wheel_tick');
      return;
    }

    unawaited(_playNative(_wheelTickAsset, volume: heavy ? 0.55 : 0.35));
  }

  static void _safeHaptic(Future<void> Function() fn) {
    try {
      unawaited(fn().catchError((_) {}));
    } catch (_) {}
  }

  static void _playCue(String cueName, String assetPath) {
    if (!_soundEnabled) return;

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

    unawaited(_playNative(assetPath));
  }

  static Future<void> _playNative(
    String assetPath, {
    double volume = 0.75,
  }) async {
    try {
      if (!_contextConfigured) {
        final ctx = AudioContextConfig(
          focus: AudioContextConfigFocus.mixWithOthers,
          respectSilence: true,
        ).build();
        await AudioPlayer.global.setAudioContext(ctx);
        _contextConfigured = true;
      }

      final player = _player ??= AudioPlayer()
        ..setPlayerMode(PlayerMode.lowLatency);

      await player.stop();
      await player.play(AssetSource(assetPath), volume: volume);
    } catch (_) {
      // Widget tests or headless environments without native audio plugins
      // fail silently.
    }
  }

  @visibleForTesting
  static void resetForTesting() {
    _soundEnabled = true;
    _lastSoundAt = null;
    _lastWheelTickAt = null;
    debugPlaySoundOverride = null;
    clock = DateTime.now;
  }
}
