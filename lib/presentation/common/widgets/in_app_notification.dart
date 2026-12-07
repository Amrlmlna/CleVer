import 'dart:async';

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_motion.dart';

/// Top-anchored in-app push notification banner matching Clever 2.0
/// (`PushBannerCard`: Milk surface, Plum bell icon badge, subtle border/shadow,
/// and swipe-up grabber handle).
class InAppNotificationOverlay {
  static OverlayEntry? _currentEntry;

  static void show(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    final overlayState = Overlay.maybeOf(context, rootOverlay: true);
    if (overlayState == null) return;

    _currentEntry?.remove();
    _currentEntry = null;

    late OverlayEntry overlayEntry;
    overlayEntry = OverlayEntry(
      builder: (context) => _InAppNotificationWidget(
        title: title,
        body: body,
        onDismiss: () {
          if (overlayEntry.mounted) {
            overlayEntry.remove();
          }
          if (_currentEntry == overlayEntry) {
            _currentEntry = null;
          }
        },
      ),
    );

    _currentEntry = overlayEntry;
    overlayState.insert(overlayEntry);
    CleverFeedback.notification();
  }
}

class _InAppNotificationWidget extends StatefulWidget {
  final String title;
  final String body;
  final VoidCallback onDismiss;

  const _InAppNotificationWidget({
    required this.title,
    required this.body,
    required this.onDismiss,
  });

  @override
  State<_InAppNotificationWidget> createState() =>
      _InAppNotificationWidgetState();
}

class _InAppNotificationWidgetState extends State<_InAppNotificationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _offsetAnimation;
  Timer? _autoDismissTimer;
  bool _isDismissed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: CleverMotion.sheet,
      reverseDuration: const Duration(milliseconds: 220),
      vsync: this,
    );

    _offsetAnimation =
        Tween<Offset>(begin: const Offset(0.0, -1.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: CleverMotion.easeOut,
            reverseCurve: CleverMotion.exitCurve,
          ),
        );

    _controller.forward();
    _autoDismissTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        _dismiss();
      }
    });
  }

  Future<void> _dismiss() async {
    if (_isDismissed) return;
    _isDismissed = true;
    _autoDismissTimer?.cancel();
    if (mounted) {
      await _controller.reverse();
    }
    widget.onDismiss();
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Positioned(
      top: MediaQuery.paddingOf(context).top + 12,
      left: 20,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: Dismissible(
          key: UniqueKey(),
          direction: DismissDirection.up,
          onDismissed: (_) {
            if (_isDismissed) return;
            _isDismissed = true;
            _autoDismissTimer?.cancel();
            widget.onDismiss();
          },
          child: SlideTransition(
            position: _offsetAnimation,
            child: GestureDetector(
              onTap: _dismiss,
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                decoration: BoxDecoration(
                  color: CleverColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: CleverColors.borderSubtle,
                    width: CleverStrokes.hairline,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: CleverColors.surfaceInverse.withValues(
                        alpha: 0.08,
                      ),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: CleverColors.bgAi,
                            borderRadius: BorderRadius.circular(
                              CleverRadius.icon,
                            ),
                          ),
                          child: const Icon(
                            Icons.notifications_none_rounded,
                            color: CleverColors.textOnInverse,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 13.5,
                                        height: 18 / 13.5,
                                        fontWeight: FontWeight.w600,
                                        color: CleverColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    l10n?.justNow ?? 'baru saja',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      height: 14 / 11,
                                      fontWeight: FontWeight.w400,
                                      color: CleverColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              if (widget.body.trim().isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  widget.body,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    height: 17 / 12,
                                    fontWeight: FontWeight.w400,
                                    color: CleverColors.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 32,
                      height: 3,
                      decoration: BoxDecoration(
                        color: CleverColors.surfaceInverse.withValues(
                          alpha: 0.18,
                        ),
                        borderRadius: BorderRadius.circular(CleverRadius.chip),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
