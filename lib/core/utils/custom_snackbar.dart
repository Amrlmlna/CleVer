import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/feedback_service.dart';
import '../theme/clever/clever_colors.dart';

enum CleverToastKind { success, error, warning, info }

/// App-wide Clever 2.0 bottom toast notifications with semantic icon, title,
/// optional description, optional action pill, and a live auto-dismiss
/// countdown progress bar.
class CustomSnackBar {
  static OverlayEntry? _currentEntry;

  /// Show a success toast anchored at the bottom of the screen.
  static void showSuccess(
    BuildContext context,
    String message, {
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(milliseconds: 3500),
  }) {
    _show(
      context,
      message: message,
      kind: CleverToastKind.success,
      description: description,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    );
  }

  /// Show an error toast anchored at the bottom of the screen.
  static void showError(
    BuildContext context,
    String message, {
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(milliseconds: 5000),
  }) {
    _show(
      context,
      message: message,
      kind: CleverToastKind.error,
      description: description,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    );
  }

  /// Show an info toast anchored at the bottom of the screen.
  static void showInfo(
    BuildContext context,
    String message, {
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(milliseconds: 3500),
  }) {
    _show(
      context,
      message: message,
      kind: CleverToastKind.info,
      description: description,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    );
  }

  /// Show a warning toast anchored at the bottom of the screen.
  static void showWarning(
    BuildContext context,
    String message, {
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(milliseconds: 4500),
  }) {
    _show(
      context,
      message: message,
      kind: CleverToastKind.warning,
      description: description,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    );
  }

  /// Immediately removes any active toast overlay.
  static void dismissCurrent() {
    final entry = _currentEntry;
    _currentEntry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  static String _normalizeErrorMessage(String errorMsg) {
    if (errorMsg.contains('firebase_auth/email-already-in-use')) {
      return 'This email address is already in use by another account.';
    }
    if (errorMsg.contains('firebase_auth/invalid-credential') ||
        errorMsg.contains('firebase_auth/wrong-password')) {
      return 'Invalid email or password. Please try again.';
    }
    if (errorMsg.contains('firebase_auth/weak-password')) {
      return 'The password provided is too weak.';
    }
    if (errorMsg.contains('firebase_auth/too-many-requests')) {
      return 'Too many login attempts. Please try again later.';
    }
    if (errorMsg.contains('firebase_auth/user-not-found')) {
      return 'No user found with this email address.';
    }
    if (errorMsg.contains('firebase_auth/network-request-failed')) {
      return 'Network error. Please check your internet connection.';
    }

    final regex = RegExp(r'\[.*?\] \s*');
    final cleaned = errorMsg.replaceAll(regex, '').trim();

    if (cleaned.startsWith('Exception: ')) {
      return cleaned.substring(11);
    }
    return cleaned;
  }

  static void _show(
    BuildContext context, {
    required String message,
    required CleverToastKind kind,
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
    required Duration duration,
  }) {
    final sanitizedMessage = _normalizeErrorMessage(message);
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    dismissCurrent();

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _BottomToast(
        title: sanitizedMessage,
        kind: kind,
        description: description,
        actionLabel: actionLabel,
        onAction: onAction,
        duration: duration,
        onDismissed: () {
          if (entry.mounted) {
            entry.remove();
          }
          if (_currentEntry == entry) {
            _currentEntry = null;
          }
        },
      ),
    );

    _currentEntry = entry;
    overlay.insert(entry);
    switch (kind) {
      case CleverToastKind.success:
        CleverFeedback.success();
      case CleverToastKind.error:
      case CleverToastKind.warning:
        CleverFeedback.error();
      case CleverToastKind.info:
        break;
    }
  }
}

class _BottomToast extends StatefulWidget {
  final String title;
  final CleverToastKind kind;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
  final VoidCallback onDismissed;

  const _BottomToast({
    required this.title,
    required this.kind,
    this.description,
    this.actionLabel,
    this.onAction,
    required this.duration,
    required this.onDismissed,
  });

  @override
  State<_BottomToast> createState() => _BottomToastState();
}

class _BottomToastState extends State<_BottomToast>
    with TickerProviderStateMixin {
  late final AnimationController _enterController;
  late final AnimationController _countdownController;
  late final Animation<Offset> _offsetAnimation;
  late final Animation<double> _fadeAnimation;
  bool _isDismissed = false;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 220),
      vsync: this,
    );

    _offsetAnimation =
        Tween<Offset>(begin: const Offset(0.0, 1.0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _enterController,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        );

    _fadeAnimation = CurvedAnimation(
      parent: _enterController,
      curve: Curves.easeOut,
    );

    _countdownController = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          _dismiss();
        }
      });

    _enterController.forward();
    _countdownController.forward();
  }

  void _resumeCountdown() {
    if (mounted &&
        !_isDismissed &&
        !_countdownController.isAnimating &&
        _countdownController.status != AnimationStatus.completed) {
      _countdownController.forward();
    }
  }

  Future<void> _dismiss() async {
    if (_isDismissed) return;
    _isDismissed = true;
    _countdownController.stop();
    if (mounted) {
      await _enterController.reverse();
    }
    widget.onDismissed();
  }

  @override
  void dispose() {
    _enterController.dispose();
    _countdownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final paddingBottom = MediaQuery.paddingOf(context).bottom;
    final bottomOffset = viewInsetsBottom > 0
        ? viewInsetsBottom + 16
        : paddingBottom + 88;
    final palette = _ToastPalette.forKind(widget.kind);

    return Positioned(
      bottom: bottomOffset,
      left: 20,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: Dismissible(
          key: UniqueKey(),
          direction: DismissDirection.down,
          onDismissed: (_) {
            if (_isDismissed) return;
            _isDismissed = true;
            widget.onDismissed();
          },
          child: Listener(
            onPointerDown: (_) => _countdownController.stop(),
            onPointerUp: (_) => _resumeCountdown(),
            onPointerCancel: (_) => _resumeCountdown(),
            child: Semantics(
              liveRegion: true,
              child: SlideTransition(
                position: _offsetAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: palette.background,
                      borderRadius: BorderRadius.circular(20),
                      border: palette.borderColor != null
                          ? Border.all(
                              color: palette.borderColor!,
                              width: 1,
                            )
                          : null,
                      boxShadow: palette.boxShadow,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
                          child: Row(
                            children: [
                              _LeadingBadge(
                                kind: widget.kind,
                                palette: palette,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        height: 17 / 13,
                                        fontWeight: FontWeight.w600,
                                        color: palette.titleColor,
                                      ),
                                    ),
                                    if (widget.description != null &&
                                        widget.description!.trim().isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        widget.description!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.inter(
                                          fontSize: 11.5,
                                          height: 15 / 11.5,
                                          fontWeight: FontWeight.w400,
                                          color: palette.descColor,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (widget.actionLabel != null &&
                                  widget.onAction != null) ...[
                                const SizedBox(width: 10),
                                GestureDetector(
                                  onTap: () {
                                    widget.onAction?.call();
                                    _dismiss();
                                  },
                                  child: Semantics(
                                    button: true,
                                    label: widget.actionLabel ?? l10n?.close,
                                    child: Container(
                                      height: 28,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: palette.actionBg,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        widget.actionLabel!,
                                        style: GoogleFonts.inter(
                                          fontSize: 11.5,
                                          height: 14 / 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: palette.actionFg,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 3,
                          child: ColoredBox(
                            color: palette.trackBg,
                            child: AnimatedBuilder(
                              animation: _countdownController,
                              builder: (context, child) {
                                final remaining =
                                    (1.0 - _countdownController.value).clamp(
                                      0.0,
                                      1.0,
                                    );
                                return FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: remaining,
                                  child: child,
                                );
                              },
                              child: ColoredBox(color: palette.trackFill),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LeadingBadge extends StatelessWidget {
  const _LeadingBadge({required this.kind, required this.palette});

  final CleverToastKind kind;
  final _ToastPalette palette;

  @override
  Widget build(BuildContext context) {
    Widget symbol;
    switch (kind) {
      case CleverToastKind.success:
        symbol = Icon(
          Icons.check_rounded,
          size: 18,
          color: palette.iconFg,
        );
      case CleverToastKind.error:
      case CleverToastKind.warning:
        symbol = Text(
          '!',
          style: GoogleFonts.inter(
            fontSize: 14,
            height: 16 / 14,
            fontWeight: FontWeight.w700,
            color: palette.iconFg,
          ),
        );
      case CleverToastKind.info:
        symbol = Text(
          'i',
          style: GoogleFonts.inter(
            fontSize: 14,
            height: 16 / 14,
            fontWeight: FontWeight.w700,
            color: palette.iconFg,
          ),
        );
    }

    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.iconBg,
        shape: BoxShape.circle,
      ),
      child: symbol,
    );
  }
}

class _ToastPalette {
  final Color background;
  final Color? borderColor;
  final List<BoxShadow>? boxShadow;
  final Color iconBg;
  final Color iconFg;
  final Color titleColor;
  final Color descColor;
  final Color actionBg;
  final Color actionFg;
  final Color trackBg;
  final Color trackFill;

  const _ToastPalette({
    required this.background,
    this.borderColor,
    this.boxShadow,
    required this.iconBg,
    required this.iconFg,
    required this.titleColor,
    required this.descColor,
    required this.actionBg,
    required this.actionFg,
    required this.trackBg,
    required this.trackFill,
  });

  factory _ToastPalette.forKind(CleverToastKind kind) {
    switch (kind) {
      case CleverToastKind.success:
        return _ToastPalette(
          background: CleverColors.surfaceInverse,
          iconBg: CleverColors.surfaceSuccess,
          iconFg: CleverColors.textSuccess,
          titleColor: CleverColors.textOnDark,
          descColor: CleverColors.bgCanvas.withValues(alpha: 0.72),
          actionBg: CleverColors.textOnDark.withValues(alpha: 0.14),
          actionFg: CleverColors.surfaceSuccess,
          trackBg: CleverColors.textOnDark.withValues(alpha: 0.12),
          trackFill: CleverColors.surfaceSuccess,
        );
      case CleverToastKind.error:
        return _ToastPalette(
          background: CleverColors.bgDanger,
          iconBg: CleverColors.textOnDark.withValues(alpha: 0.16),
          iconFg: CleverColors.textOnDark,
          titleColor: CleverColors.textOnDark,
          descColor: CleverColors.textOnDark.withValues(alpha: 0.78),
          actionBg: CleverColors.surfaceOnDark,
          actionFg: CleverColors.textDanger,
          trackBg: CleverColors.textOnDark.withValues(alpha: 0.16),
          trackFill: CleverColors.textOnDark.withValues(alpha: 0.85),
        );
      case CleverToastKind.warning:
        return _ToastPalette(
          background: CleverColors.surfaceField,
          borderColor: CleverColors.bgAction.withValues(alpha: 0.30),
          iconBg: CleverColors.bgAction,
          iconFg: CleverColors.textOnDark,
          titleColor: CleverColors.textPrimary,
          descColor: CleverColors.textSecondary,
          actionBg: CleverColors.surfaceInverse,
          actionFg: CleverColors.textOnDark,
          trackBg: CleverColors.bgAction.withValues(alpha: 0.16),
          trackFill: CleverColors.bgAction,
        );
      case CleverToastKind.info:
        return _ToastPalette(
          background: CleverColors.surfaceRaised,
          borderColor: CleverColors.borderSubtle,
          boxShadow: [
            BoxShadow(
              color: CleverColors.surfaceInverse.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
          iconBg: CleverColors.surfaceInverse,
          iconFg: CleverColors.textOnInverse,
          titleColor: CleverColors.textPrimary,
          descColor: CleverColors.textSecondary,
          actionBg: CleverColors.surfaceSelected,
          actionFg: CleverColors.textPrimary,
          trackBg: CleverColors.surfaceInverse.withValues(alpha: 0.10),
          trackFill: CleverColors.surfaceInverse,
        );
    }
  }
}
