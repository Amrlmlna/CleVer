import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../common/widgets/app_loading_screen.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_offline_screen.dart';
import '../../common/widgets/clever_page_header.dart';
import '../providers/template_provider.dart';
import '../providers/template_selection_controller.dart';
import '../../../core/services/payment_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/subscription_formatter.dart';
import 'template_grid_item.dart';
import 'dart:async';

class StyleSelectionContent extends ConsumerWidget {
  final VoidCallback onExport;

  const StyleSelectionContent({super.key, required this.onExport});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(templateSelectionControllerProvider);
    final l10n = AppLocalizations.of(context)!;

    if (state.isLoading) {
      return AppLoadingScreen(
        badge: l10n.loadingTemplatesBadge,
        messages: [
          l10n.fetchingTemplates,
          l10n.preparingGallery,
          l10n.loadingPreview,
        ],
      );
    }

    if (state.errorMessage != null) {
      return CleverOfflineScreen(
        title: state.errorMessage!,
        message: l10n.errorRetryHint,
        onRetry: () => ref.invalidate(templatesProvider),
      );
    }

    final templates = state.templates;
    final selectedStyleId = state.selectedStyleId;

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: Column(
        children: [
          CleverPageHeader(
            title: l10n.selectTemplate,
            showBack: true,
            trailing: templates.isEmpty
                ? null
                : _SubscriptionBadge(
                    isSubscribed: templates.any((t) => t.isSubscribed),
                    expiryDate: templates.first.subscriptionExpiry,
                  ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 20,
                mainAxisSpacing: 24,
              ),
              itemCount: templates.length,
              itemBuilder: (context, index) {
                final template = templates[index];
                return TemplateGridItem(
                  template: template,
                  isSelected: template.id == selectedStyleId,
                  onTap: () async {
                    if (template.isLocked) {
                      final purchased = await PaymentService.presentPaywall(
                        context,
                      );
                      if (purchased) {
                        ref.invalidate(templateSelectionControllerProvider);
                      }
                    } else {
                      ref
                          .read(templateSelectionControllerProvider.notifier)
                          .selectStyle(template.id);
                    }
                  },
                );
              },
            ),
          ),
          _BottomExportButton(
            onPressed: onExport,
            label: l10n.previewTemplate,
          ),
        ],
      ),
    );
  }
}

class _SubscriptionBadge extends StatefulWidget {
  final bool isSubscribed;
  final DateTime? expiryDate;

  const _SubscriptionBadge({required this.isSubscribed, this.expiryDate});

  @override
  State<_SubscriptionBadge> createState() => _SubscriptionBadgeState();
}

class _SubscriptionBadgeState extends State<_SubscriptionBadge> {
  Timer? _timer;
  String _timeLeft = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateTimeLeft();
        _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
          if (mounted) _updateTimeLeft();
        });
      }
    });
  }

  @override
  void didUpdateWidget(_SubscriptionBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expiryDate != widget.expiryDate ||
        oldWidget.isSubscribed != widget.isSubscribed) {
      _updateTimeLeft();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateTimeLeft() {
    if (!widget.isSubscribed || widget.expiryDate == null) {
      if (mounted) setState(() => _timeLeft = '');
      return;
    }

    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;

    final timeStr = SubscriptionFormatter.formatRemainingTime(
      widget.expiryDate!,
      l10n,
    );

    if (mounted) setState(() => _timeLeft = timeStr);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLifetime =
        widget.isSubscribed &&
        widget.expiryDate != null &&
        widget.expiryDate!.difference(DateTime.now()).inDays > 365 * 10;

    final label = isLifetime
        ? l10n.passLifetime
        : widget.isSubscribed
        ? (_timeLeft.isEmpty ? l10n.active : _timeLeft)
        : l10n.free;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: CleverColors.bgCanvas,
        borderRadius: BorderRadius.circular(CleverRadius.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            widget.isSubscribed ? Icons.bolt_rounded : Icons.stars_rounded,
            size: 14,
            color: CleverColors.textPrimary,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: CleverTypography.microWeight(FontWeight.w600).copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomExportButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;

  const _BottomExportButton({required this.onPressed, required this.label});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: CleverButton(label: label, onTap: onPressed),
      ),
    );
  }
}
