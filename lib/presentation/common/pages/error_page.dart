import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../widgets/clever/clever_button.dart';

class ErrorPageArgs {
  final String title;
  final String message;
  final String? technicalDetails;
  final VoidCallback? onRetry;

  const ErrorPageArgs({
    required this.title,
    required this.message,
    this.technicalDetails,
    this.onRetry,
  });
}

class ErrorPage extends StatelessWidget {
  final ErrorPageArgs args;

  const ErrorPage({super.key, required this.args});

  void _copyToClipboard(BuildContext context) {
    if (args.technicalDetails != null) {
      Clipboard.setData(ClipboardData(text: args.technicalDetails!));
      CustomSnackBar.showSuccess(
        context,
        AppLocalizations.of(context)!.errorDetailsCopied,
      );
    }
  }

  void _goHome(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: CleverColors.surfaceField,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  size: 36,
                  color: CleverColors.textDanger,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                args.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 28,
                  height: 34 / 28,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.6,
                  color: CleverColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                args.message,
                textAlign: TextAlign.center,
                style: CleverTypography.bodySm.copyWith(
                  color: CleverColors.textSecondary,
                ),
              ),
              if (args.technicalDetails != null) ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: CleverColors.surfaceSelected,
                    borderRadius: BorderRadius.circular(CleverRadius.field),
                    border: Border.all(
                      color: CleverColors.borderSubtle,
                      width: CleverStrokes.hairline,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.technicalDetails,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              height: 16 / 12,
                              fontWeight: FontWeight.w600,
                              color: CleverColors.textSecondary,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _copyToClipboard(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: CleverColors.bgCanvas,
                                borderRadius: BorderRadius.circular(
                                  CleverRadius.chip,
                                ),
                              ),
                              child: Text(
                                l10n.copyLabel,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  height: 16 / 12,
                                  fontWeight: FontWeight.w500,
                                  color: CleverColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        args.technicalDetails!,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w400,
                          color: CleverColors.textSecondary,
                        ),
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              if (args.onRetry != null) ...[
                CleverButton(label: l10n.retry, onTap: args.onRetry),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: TextButton(
                    onPressed: () => _goHome(context),
                    style: TextButton.styleFrom(
                      backgroundColor: CleverColors.surfaceSelected,
                      foregroundColor: CleverColors.textPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          CleverRadius.button,
                        ),
                      ),
                    ),
                    child: Text(
                      l10n.goHome,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: CleverColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ] else
                CleverButton(
                  label: l10n.goHome,
                  onTap: () => _goHome(context),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
