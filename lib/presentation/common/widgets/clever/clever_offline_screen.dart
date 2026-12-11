import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'clever_button.dart';

/// The global no-internet state (user-exported router art): what replaces
/// every offline surface — the connectivity gate, and network-family
/// errors caught by the global ErrorWidget replacement. Layout and strings
/// are supplied by the caller so the same art serves both.
class CleverOfflineScreen extends StatelessWidget {
  const CleverOfflineScreen({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/no_internet.png',
                  width: 240,
                  cacheWidth: 720,
                  filterQuality: FilterQuality.medium,
                ),
                const SizedBox(height: 32),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: CleverTypography.h2.copyWith(
                    color: CleverColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: CleverTypography.bodySm.copyWith(
                    color: CleverColors.textSecondary,
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 32),
                  SizedBox(
                    width: 220,
                    child: CleverButton(
                      label: AppLocalizations.of(context)!.retry,
                      onTap: onRetry,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Covers every route (wired into MaterialApp.builder) while the device
/// has no connectivity, and auto-resumes the app the moment a connection
/// is back — no manual retry needed for the gate itself.
class ConnectivityGate extends StatefulWidget {
  const ConnectivityGate({super.key, required this.child});

  final Widget child;

  @override
  State<ConnectivityGate> createState() => _ConnectivityGateState();
}

class _ConnectivityGateState extends State<ConnectivityGate> {
  bool _offline = false;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  @override
  void initState() {
    super.initState();
    _check();
    _subscription = Connectivity().onConnectivityChanged.listen(_apply);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    _apply(await Connectivity().checkConnectivity());
  }

  void _apply(List<ConnectivityResult> results) {
    final offline =
        results.isNotEmpty &&
        results.every((r) => r == ConnectivityResult.none);
    if (offline != _offline && mounted) {
      setState(() => _offline = offline);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Stack(
      children: [
        widget.child,
        if (_offline)
          Positioned.fill(
            child: CleverOfflineScreen(
              title: l10n.offlineTitle,
              message: l10n.offlineMessage,
              onRetry: _check,
            ),
          ),
      ],
    );
  }
}

/// Root-level restart lever for the last-resort error page: swaps the key
/// above [ProviderScope], so a restart also resets provider state.
class RestartWidget extends StatefulWidget {
  const RestartWidget({super.key, required this.child});

  final Widget child;

  static void restart(BuildContext context) {
    context
        .findAncestorStateOfType<_RestartWidgetState>()
        ?._restartApp();
  }

  @override
  State<RestartWidget> createState() => _RestartWidgetState();
}

class _RestartWidgetState extends State<RestartWidget> {
  Key _key = UniqueKey();

  void _restartApp() => setState(() => _key = UniqueKey());

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: _key, child: widget.child);
  }
}
