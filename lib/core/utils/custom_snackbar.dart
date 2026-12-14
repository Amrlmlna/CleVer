import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import '../services/feedback_service.dart';
import '../theme/clever/clever_colors.dart';
import '../theme/clever/clever_dimensions.dart';
import '../theme/clever/clever_motion.dart';
import '../theme/clever/clever_typography.dart';

enum CleverToastKind { success, error, warning, info }

/// Provides extra bottom clearance for [CustomSnackBar] inside layout shells
/// that render persistent bottom chrome (e.g. floating navigation or sticky
/// bottom action bars).
class CleverToastInset extends InheritedWidget {
  final double bottomOffset;

  const CleverToastInset({
    super.key,
    required this.bottomOffset,
    required super.child,
  });

  /// Returns the inherited bottom clearance, or [CleverSpacing.space16] when
  /// no enclosing shell overrides it. Uses [getInheritedWidgetOfExactType] so
  /// imperative toast calls outside `build()` never register a dependency.
  static double of(BuildContext context) {
    return context
            .getInheritedWidgetOfExactType<CleverToastInset>()
            ?.bottomOffset ??
        CleverSpacing.space16;
  }

  @override
  bool updateShouldNotify(CleverToastInset oldWidget) =>
      bottomOffset != oldWidget.bottomOffset;
}

/// App-wide Clever 2.0 bottom toast notifications with semantic icon, title,
/// optional description, optional action pill (or close button), swipe/tap
/// dismissal, and a live auto-dismiss countdown progress bar.
class CustomSnackBar {
  @visibleForTesting
  static const Key toastKey = ValueKey('clever_custom_snackbar');

  static OverlayEntry? _currentEntry;
  static VoidCallback? _currentCleanup;

  /// Show a success toast anchored at the bottom of the screen.
  static void showSuccess(
    BuildContext context,
    String message, {
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
    double? bottomOffset,
    Duration duration = const Duration(milliseconds: 3500),
  }) {
    _show(
      context,
      message: message,
      kind: CleverToastKind.success,
      description: description,
      actionLabel: actionLabel,
      onAction: onAction,
      bottomOffset: bottomOffset,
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
    double? bottomOffset,
    Duration duration = const Duration(milliseconds: 5000),
  }) {
    _show(
      context,
      message: message,
      kind: CleverToastKind.error,
      description: description,
      actionLabel: actionLabel,
      onAction: onAction,
      bottomOffset: bottomOffset,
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
    double? bottomOffset,
    Duration duration = const Duration(milliseconds: 3500),
  }) {
    _show(
      context,
      message: message,
      kind: CleverToastKind.info,
      description: description,
      actionLabel: actionLabel,
      onAction: onAction,
      bottomOffset: bottomOffset,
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
    double? bottomOffset,
    Duration duration = const Duration(milliseconds: 4500),
  }) {
    _show(
      context,
      message: message,
      kind: CleverToastKind.warning,
      description: description,
      actionLabel: actionLabel,
      onAction: onAction,
      bottomOffset: bottomOffset,
      duration: duration,
    );
  }

  /// Immediately removes and disposes any active toast overlay.
  static void dismissCurrent() {
    final cleanup = _currentCleanup;
    if (cleanup != null) {
      cleanup();
      return;
    }
    final entry = _currentEntry;
    _currentEntry = null;
    if (entry != null) {
      if (entry.mounted) {
        entry.remove();
      }
      entry.dispose();
    }
  }

  /// Builds the exact toast card widget for isolated visual previews/tests.
  @visibleForTesting
  static Widget buildToastCardForPreview({
    required String title,
    required CleverToastKind kind,
    String? description,
    String? actionLabel,
    VoidCallback? onAction,
    double progress = 0.65,
    String closeLabel = 'close',
  }) {
    return _ToastCard(
      title: title,
      kind: kind,
      description: description,
      actionLabel: actionLabel,
      onAction: onAction,
      onDismissTap: () {},
      progressAnimation: AlwaysStoppedAnimation<double>(
        1.0 - progress.clamp(0.0, 1.0),
      ),
      closeLabel: closeLabel,
    );
  }

  static String _normalizeErrorMessage(
    String errorMsg,
    AppLocalizations? l10n,
  ) {
    if (errorMsg.contains('firebase_auth/email-already-in-use')) {
      return l10n?.authErrorEmailInUse ??
          'this email address is already in use by another account.';
    }
    if (errorMsg.contains('firebase_auth/invalid-credential') ||
        errorMsg.contains('firebase_auth/wrong-password')) {
      return l10n?.authErrorInvalidCredential ??
          'invalid email or password. please try again.';
    }
    if (errorMsg.contains('firebase_auth/weak-password')) {
      return l10n?.authErrorWeakPassword ??
          'the password provided is too weak.';
    }
    if (errorMsg.contains('firebase_auth/too-many-requests')) {
      return l10n?.authErrorTooManyRequests ??
          'too many login attempts. please try again later.';
    }
    if (errorMsg.contains('firebase_auth/user-not-found')) {
      return l10n?.authErrorUserNotFound ??
          'no user found with this email address.';
    }
    if (errorMsg.contains('firebase_auth/network-request-failed')) {
      return l10n?.authErrorNetworkFailed ??
          'network error. please check your internet connection.';
    }

    final regex = RegExp(r'\[.*?\]\s*');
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
    double? bottomOffset,
    required Duration duration,
  }) {
    final l10n = AppLocalizations.of(context);
    final resolvedTitle = kind == CleverToastKind.error
        ? _normalizeErrorMessage(message, l10n)
        : message.trim();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final resolvedBottomOffset =
        bottomOffset ??
        (ModalRoute.of(context) is PopupRoute
            ? CleverSpacing.space16
            : CleverToastInset.of(context));

    dismissCurrent();

    late final OverlayEntry entry;
    var disposed = false;
    void cleanup() {
      if (disposed) return;
      disposed = true;
      if (entry.mounted) {
        entry.remove();
      }
      entry.dispose();
      if (_currentEntry == entry) {
        _currentEntry = null;
        _currentCleanup = null;
      }
    }

    entry = OverlayEntry(
      builder: (_) => _BottomToast(
        title: resolvedTitle,
        kind: kind,
        description: description,
        actionLabel: actionLabel,
        onAction: onAction,
        bottomOffset: resolvedBottomOffset,
        duration: duration,
        onDismissed: cleanup,
      ),
    );

    _currentEntry = entry;
    _currentCleanup = cleanup;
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
  final double bottomOffset;
  final Duration duration;
  final VoidCallback onDismissed;

  const _BottomToast({
    required this.title,
    required this.kind,
    this.description,
    this.actionLabel,
    this.onAction,
    required this.bottomOffset,
    required this.duration,
    required this.onDismissed,
  });

  @override
  State<_BottomToast> createState() => _BottomToastState();
}

class _BottomToastState extends State<_BottomToast>
    with TickerProviderStateMixin {
  final Key _dismissKey = UniqueKey();
  late final AnimationController _enterController;
  late final AnimationController _countdownController;
  late final Animation<Offset> _offsetAnimation;
  late final Animation<double> _fadeAnimation;
  bool _isDismissed = false;
  bool _isPointerHeld = false;
  bool _accessibleNav = false;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(
      duration: CleverMotion.transition,
      reverseDuration: CleverMotion.reverseTransition,
      vsync: this,
    );

    _offsetAnimation =
        Tween<Offset>(begin: const Offset(0.0, 1.0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _enterController,
            curve: CleverMotion.easeOut,
            reverseCurve: CleverMotion.exitCurve,
          ),
        );

    _fadeAnimation = CurvedAnimation(
      parent: _enterController,
      curve: CleverMotion.easeOut,
      reverseCurve: CleverMotion.exitCurve,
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final accessibleNav = MediaQuery.accessibleNavigationOf(context);
    if (accessibleNav == _accessibleNav) return;
    _accessibleNav = accessibleNav;
    if (_accessibleNav) {
      _countdownController.stop();
    } else {
      _resumeCountdown();
    }
  }

  void _pauseCountdown() {
    _isPointerHeld = true;
    _countdownController.stop();
  }

  void _resumeCountdown() {
    _isPointerHeld = false;
    if (mounted &&
        !_isDismissed &&
        !_accessibleNav &&
        !_countdownController.isAnimating &&
        _countdownController.status != AnimationStatus.completed) {
      _countdownController.forward();
    }
  }

  Future<void> _dismiss() async {
    if (_isDismissed) return;
    _isDismissed = true;
    _countdownController.stop();
    if (mounted && !CleverMotion.reduceMotion(context)) {
      await _enterController.reverse();
    }
    widget.onDismissed();
  }

  void _completeImmediateDismiss() {
    if (_isDismissed) return;
    _isDismissed = true;
    _countdownController.stop();
    widget.onDismissed();
  }

  void _handleActionTap() {
    if (_isDismissed) return;
    widget.onAction?.call();
    _dismiss();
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
    final bottom = viewInsetsBottom > 0
        ? viewInsetsBottom + CleverSpacing.space16
        : paddingBottom + widget.bottomOffset;
    final reduceMotion = CleverMotion.reduceMotion(context);

    Widget content = _ToastCard(
      cardKey: CustomSnackBar.toastKey,
      title: widget.title,
      kind: widget.kind,
      description: widget.description,
      actionLabel: widget.actionLabel,
      onAction: widget.onAction != null ? _handleActionTap : null,
      onDismissTap: _dismiss,
      progressAnimation: _countdownController,
      closeLabel: l10n?.close ?? 'close',
    );

    content = FadeTransition(opacity: _fadeAnimation, child: content);
    if (!reduceMotion) {
      content = SlideTransition(position: _offsetAnimation, child: content);
    }

    return AnimatedPositioned(
      duration: reduceMotion ? Duration.zero : CleverMotion.fast,
      curve: CleverMotion.easeOut,
      bottom: bottom,
      left: CleverSpacing.space24,
      right: CleverSpacing.space24,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Material(
            color: Colors.transparent,
            child: Dismissible(
              key: _dismissKey,
              direction: DismissDirection.horizontal,
              onDismissed: (_) => _completeImmediateDismiss(),
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _dismiss,
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0) > 200) {
                    _dismiss();
                  }
                },
                child: Listener(
                  onPointerDown: (_) => _pauseCountdown(),
                  onPointerUp: (_) {
                    if (_isPointerHeld) _resumeCountdown();
                  },
                  onPointerCancel: (_) {
                    if (_isPointerHeld) _resumeCountdown();
                  },
                  child: Semantics(liveRegion: true, child: content),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastCard extends StatelessWidget {
  const _ToastCard({
    this.cardKey,
    required this.title,
    required this.kind,
    this.description,
    this.actionLabel,
    this.onAction,
    required this.onDismissTap,
    required this.progressAnimation,
    required this.closeLabel,
  });

  final Key? cardKey;
  final String title;
  final CleverToastKind kind;
  final String? description;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismissTap;
  final Animation<double> progressAnimation;
  final String closeLabel;

  @override
  Widget build(BuildContext context) {
    final palette = _ToastPalette.forKind(kind);
    final hasAction = actionLabel != null && onAction != null;
    final hasDescription =
        description != null && description!.trim().isNotEmpty;

    return Container(
      key: cardKey,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(CleverRadius.field),
        border: palette.borderColor != null
            ? Border.all(
                color: palette.borderColor!,
                width: CleverStrokes.hairline,
              )
            : null,
        boxShadow: palette.boxShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              CleverSpacing.space12,
              6,
              hasAction ? CleverSpacing.space12 : CleverSpacing.space4,
              6,
            ),
            child: Row(
              children: [
                _LeadingBadge(kind: kind, palette: palette),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: CleverTypography.labelWeight(
                          FontWeight.w600,
                        ).copyWith(color: palette.titleColor),
                      ),
                      if (hasDescription) ...[
                        const SizedBox(height: 2),
                        Text(
                          description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: CleverTypography.caption.copyWith(
                            color: palette.descColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: CleverSpacing.space4),
                if (hasAction)
                  _ActionPill(
                    label: actionLabel!,
                    palette: palette,
                    onTap: onAction!,
                  )
                else
                  _CloseButton(
                    label: closeLabel,
                    color: palette.closeFg,
                    onTap: onDismissTap,
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 3,
            child: ColoredBox(
              color: palette.trackBg,
              child: AnimatedBuilder(
                animation: progressAnimation,
                builder: (context, child) {
                  final remaining = (1.0 - progressAnimation.value).clamp(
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
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.label,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final _ToastPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(CleverRadius.chip),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: CleverSizes.touchMin),
            child: Center(
              widthFactor: 1,
              child: Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: 11),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.actionBg,
                  borderRadius: BorderRadius.circular(CleverRadius.chip),
                ),
                child: Text(
                  label,
                  style: CleverTypography.microWeight(
                    FontWeight.w600,
                  ).copyWith(color: palette.actionFg),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(CleverRadius.chip),
          child: SizedBox(
            width: CleverSizes.touchMin,
            height: CleverSizes.touchMin,
            child: Icon(Icons.close_rounded, size: 16, color: color),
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
    final symbolStyle = CleverTypography.labelWeight(
      FontWeight.w700,
    ).copyWith(color: palette.iconFg, height: 1.0);

    final Widget symbol = switch (kind) {
      CleverToastKind.success => Icon(
        Icons.check_rounded,
        size: 18,
        color: palette.iconFg,
      ),
      CleverToastKind.error ||
      CleverToastKind.warning => Text('!', style: symbolStyle),
      CleverToastKind.info => Text('i', style: symbolStyle),
    };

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
  final Color closeFg;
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
    required this.closeFg,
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
          closeFg: CleverColors.textOnDark.withValues(alpha: 0.72),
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
          closeFg: CleverColors.textOnDark.withValues(alpha: 0.78),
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
          closeFg: CleverColors.textSecondary,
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
          closeFg: CleverColors.textSecondary,
          trackBg: CleverColors.surfaceInverse.withValues(alpha: 0.10),
          trackFill: CleverColors.surfaceInverse,
        );
    }
  }
}
