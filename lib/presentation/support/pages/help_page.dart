import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/faq_item.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../legal/data/clever_legal_doc.dart';
import '../../common/widgets/clever_page_header.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _appVersion = 'v${packageInfo.version} (${packageInfo.buildNumber})';
    });
  }

  Future<void> _contactSupport() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'cvfast.contact@gmail.com',
      query:
          'subject=Bantuan Aplikasi CV Master&body=Halo tim support, saya butuh bantuan...',
    );

    if (!await launchUrl(emailLaunchUri)) {
      if (mounted) {
        CustomSnackBar.showError(
          context,
          AppLocalizations.of(context)!.cantOpenEmail,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleverPageHeader(title: l10n.helpSupport, showBack: true),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _SupportCard(
                          icon: Icons.email_outlined,
                          title: 'Email',
                          subtitle: l10n.contactSupport,
                          onTap: _contactSupport,
                        ),
                      ),
                      const SizedBox(width: CleverSpacing.space16),
                      Expanded(
                        child: _SupportCard(
                          icon: Icons.feedback_outlined,
                          title: l10n.feedback,
                          subtitle: l10n.suggestionsBugs,
                          onTap: () => context.push('/support/feedback'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CleverSpacing.space40),
                  Text(
                    l10n.frequentQuestions,
                    style: CleverTypography.h3.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  FAQItem(
                    question: l10n.faqFreeQuestion,
                    answer: l10n.faqFreeAnswer,
                  ),
                  FAQItem(
                    question: l10n.faqEditQuestion,
                    answer: l10n.faqEditAnswer,
                  ),
                  FAQItem(
                    question: l10n.faqDataQuestion,
                    answer: l10n.faqDataAnswer,
                  ),
                  FAQItem(
                    question: l10n.faqPdfQuestion,
                    answer: l10n.faqPdfAnswer,
                  ),
                  const SizedBox(height: CleverSpacing.space40),
                  Center(
                    child: Column(
                      children: [
                        Opacity(
                          opacity: 0.5,
                          child: Image.asset(
                            'assets/icon/logo_mark.png',
                            width: 48,
                            height: 48,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                                  Icons.description,
                                  size: 48,
                                  color: CleverColors.textSecondary,
                                ),
                          ),
                        ),
                        const SizedBox(height: CleverSpacing.space12),
                        Text(
                          'CleVer $_appVersion',
                          style: CleverTypography.caption.copyWith(
                            color: CleverColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: CleverSpacing.space8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextButton(
                              onPressed: () => context.push(
                                AppRoutes.legal,
                                extra: CleverLegalDoc.privacy,
                              ),
                              child: Text(
                                l10n.privacyPolicy,
                                style: CleverTypography.label.copyWith(
                                  color: CleverColors.textSecondary,
                                ),
                              ),
                            ),
                            Text(
                              '|',
                              style: CleverTypography.caption.copyWith(
                                color: CleverColors.textSecondary,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.push(
                                AppRoutes.legal,
                                extra: CleverLegalDoc.terms,
                              ),
                              child: Text(
                                l10n.termsOfService,
                                style: CleverTypography.label.copyWith(
                                  color: CleverColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SupportCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CleverRadius.card),
        child: Container(
          padding: const EdgeInsets.all(CleverSpacing.space16),
          decoration: BoxDecoration(
            color: CleverColors.surfaceSelected,
            borderRadius: BorderRadius.circular(CleverRadius.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: CleverColors.surfaceInverse,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: CleverColors.textOnDark, size: 20),
              ),
              const SizedBox(height: CleverSpacing.space16),
              Text(
                title,
                style: CleverTypography.bodyStrong.copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
              const SizedBox(height: CleverSpacing.space4),
              Text(
                subtitle,
                style: CleverTypography.caption.copyWith(
                  color: CleverColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
