import 'dart:async';
import 'dart:io';

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../../../core/services/ad_service.dart';
import '../../../core/services/app_update_service.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../data/datasources/remote_cv_datasource.dart';
import '../../../domain/entities/cover_letter.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever_page_scaffold.dart';
import '../../home/providers/paywall_provider.dart';
import '../../paywall/models/paywall_models.dart';
import '../../paywall/providers/entitlement_provider.dart';
import '../../paywall/widgets/export_pro_prompt_dialog.dart';
import '../../profile/providers/profile_provider.dart';
import '../providers/cover_letter_provider.dart';

const List<({String id, String label})> _kCoverLetterTemplates = [
  (id: 'ats', label: 'ATS'),
  (id: 'minimalist', label: 'Minimalist'),
  (id: 'warm', label: 'Warm'),
  (id: 'executive', label: 'Executive'),
  (id: 'teal', label: 'Teal'),
];

class CoverLetterPreviewPage extends ConsumerStatefulWidget {
  const CoverLetterPreviewPage({super.key, required this.letter});

  final CoverLetter letter;

  @override
  ConsumerState<CoverLetterPreviewPage> createState() =>
      _CoverLetterPreviewPageState();
}

class _CoverLetterPreviewPageState
    extends ConsumerState<CoverLetterPreviewPage> {
  late CoverLetter _letter;
  late String _selectedTemplate;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    _letter = widget.letter;
    _selectedTemplate = _normalizeTemplate(widget.letter.templateId);
  }

  String _normalizeTemplate(String raw) {
    final lower = raw.toLowerCase();
    for (final item in _kCoverLetterTemplates) {
      if (item.id == lower) return item.id;
    }
    return 'ats';
  }

  Future<void> _copyText() async {
    final l10n = AppLocalizations.of(context)!;
    final senderName = ref.read(masterProfileProvider)?.fullName;
    await Clipboard.setData(
      ClipboardData(text: _letter.toPlainText(senderName: senderName)),
    );
    AnalyticsService().trackEvent(
      'cover_letter_copied',
      properties: {'surface': 'preview'},
    );
    if (mounted) {
      CustomSnackBar.showSuccess(context, l10n.coverLetterCopied);
    }
  }

  Future<void> _openEmail() async {
    final senderName = ref.read(masterProfileProvider)?.fullName;
    final body = _letter.toPlainText(
      senderName: senderName,
      includeSubject: false,
    );
    final uri = Uri(
      scheme: 'mailto',
      query: _encodeMailtoQuery({'subject': _letter.subject, 'body': body}),
    );
    AnalyticsService().trackEvent(
      'cover_letter_emailed',
      properties: {'locale': _letter.locale},
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  String _encodeMailtoQuery(Map<String, String> params) => params.entries
      .map(
        (e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
      )
      .join('&');

  Future<void> _exportPdf() async {
    if (_isExporting) return;
    final l10n = AppLocalizations.of(context)!;
    final attemptId = const Uuid().v4();
    final isSubscribed = ref.read(isSubscribedProvider);

    if (!isSubscribed) {
      final adAllowed = await adService.showForExport(
        context,
        attemptId: attemptId,
      );
      if (!adAllowed) {
        if (mounted) {
          CustomSnackBar.showError(context, l10n.adDismissedExportCancelled);
        }
        return;
      }
    }

    if (!mounted) return;
    setState(() => _isExporting = true);
    try {
      final profile = ref.read(masterProfileProvider);
      final senderName = (profile?.fullName.trim().isNotEmpty == true)
          ? profile!.fullName.trim()
          : 'Candidate';

      final result = await ref
          .read(remoteCoverLetterDataSourceProvider)
          .exportPdf(
            coverLetterId: _letter.id,
            templateId: _selectedTemplate,
            locale: _letter.locale,
            letterDataJson: {
              'sender': {
                'fullName': senderName,
                if (profile != null && profile.email.isNotEmpty)
                  'email': profile.email,
                if (profile?.phoneNumber != null &&
                    profile!.phoneNumber!.isNotEmpty)
                  'phoneNumber': profile.phoneNumber,
                if (profile?.location != null && profile!.location!.isNotEmpty)
                  'location': profile.location,
              },
              'jobTitle': _letter.jobTitle,
              if (_letter.company != null) 'company': _letter.company,
              if (_letter.recipientName != null)
                'recipientName': _letter.recipientName,
              if (_letter.recipientTitle != null)
                'recipientTitle': _letter.recipientTitle,
              'subject': _letter.subject,
              'salutation': _letter.salutation,
              'opening': _letter.opening,
              'bodyParagraphs': _letter.bodyParagraphs,
              'closing': _letter.closing,
              'signOff': _letter.signOff,
            },
          );

      final saved = await ref
          .read(coverLetterSyncProvider)
          .saveLocalPdfWithThumbnail(
            _letter.id,
            result.filename,
            result.pdfBytes,
          );

      final updated = _letter.copyWith(
        templateId: result.templateId,
        pdfPath: saved.pdfPath,
        thumbnailPath: saved.thumbnailPath,
        pdfUrl: result.pdfUrl,
        remotePath: result.remotePath,
        updatedAt: DateTime.now(),
      );
      _letter = updated;
      await ref.read(coverLettersProvider.notifier).save(updated);

      if (result.remainingFreeExports != null) {
        ref.read(pendingExportPromptProvider.notifier).state =
            ExportPromptState.remaining(
              result.remainingFreeExports!,
              attemptId: attemptId,
            );
      }

      unawaited(
        AnalyticsService().trackEvent(
          'cover_letter_pdf_exported',
          properties: {
            'template_id': result.templateId,
            'from_cache': result.fromCache,
            'is_subscribed': isSubscribed,
          },
        ),
      );

      if (mounted) {
        CustomSnackBar.showSuccess(context, l10n.coverLetterPdfSaved);
      }
      await OpenFilex.open(saved.pdfPath);
    } on ApiException catch (e) {
      if (e.statusCode == 402 && mounted) {
        final isDeviceLimit = e.errorCode == 'DEVICE_LIMIT_REACHED';
        if (isDeviceLimit) {
          ref.read(deviceLimitReachedProvider.notifier).markReached();
        }
        final promptState = isDeviceLimit
            ? ExportPromptState.deviceLimit(attemptId: attemptId)
            : ExportPromptState.exhausted(attemptId: attemptId);
        final action = await ExportProPromptDialog.show(
          context,
          state: promptState,
          surface: 'cover_letter_export',
        );
        if (mounted &&
            (action == ExportPromptAction.seeProPlans ||
                action == ExportPromptAction.openSpin)) {
          await ref.read(paywallPresenterProvider)(
            context,
            source: PaywallSource.coverLetterGate,
            templateId: _selectedTemplate,
            openSpinImmediately: action == ExportPromptAction.openSpin,
          );
        }
      } else if ((e.statusCode == 426 || e.errorCode == 'UPDATE_REQUIRED') &&
          mounted) {
        CustomSnackBar.showError(context, e.errorMessage);
        unawaited(AppUpdateService().checkForUpdate());
      } else if (mounted) {
        CustomSnackBar.showError(context, e.errorMessage);
      }
    } catch (_) {
      if (mounted) {
        CustomSnackBar.showError(context, l10n.errorGeneric);
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _openExistingLocalPdf() async {
    final path = _letter.pdfPath;
    if (path != null && path.isNotEmpty && await File(path).exists()) {
      await OpenFilex.open(path);
      return;
    }
    final remotePath = _letter.remotePath;
    if (remotePath != null && remotePath.isNotEmpty) {
      if (_isExporting) return;
      setState(() => _isExporting = true);
      try {
        final freshUrl = await ref
            .read(remoteCoverLetterDataSourceProvider)
            .getFreshUrl(remotePath);
        if (freshUrl.isNotEmpty) {
          final pdfResp = await http
              .get(Uri.parse(freshUrl))
              .timeout(const Duration(seconds: 60));
          if (pdfResp.statusCode == 200) {
            final safeFilename = remotePath.split('/').last;
            final saved = await ref
                .read(coverLetterSyncProvider)
                .saveLocalPdfWithThumbnail(
                  _letter.id,
                  safeFilename,
                  pdfResp.bodyBytes,
                );
            final updated = _letter.copyWith(
              pdfPath: saved.pdfPath,
              thumbnailPath: saved.thumbnailPath,
              pdfUrl: freshUrl,
              updatedAt: DateTime.now(),
            );
            _letter = updated;
            await ref.read(coverLettersProvider.notifier).save(updated);
            await OpenFilex.open(saved.pdfPath);
            return;
          }
        }
      } catch (_) {
        // Fall through to fresh export if cloud download fails.
      } finally {
        if (mounted) setState(() => _isExporting = false);
      }
    }
    await _exportPdf();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = ref.watch(masterProfileProvider);
    final senderName = (profile?.fullName.trim().isNotEmpty == true)
        ? profile!.fullName.trim()
        : 'Candidate';

    return CleverPageScaffold(
      title: l10n.coverLetterPreviewTitle,
      showBack: true,
      scrollable: true,
      bottomBar: Row(
        children: [
          _ActionIconButton(
            icon: Icons.copy_rounded,
            tooltip: l10n.coverLetterCopyText,
            onTap: _copyText,
          ),
          const SizedBox(width: 8),
          _ActionIconButton(
            icon: Icons.mail_outline_rounded,
            tooltip: l10n.coverLetterSendEmail,
            onTap: _openEmail,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: CleverButton(
              label: _isExporting
                  ? l10n.coverLetterExportingPdf
                  : l10n.coverLetterExportPdf,
              busy: _isExporting,
              onTap: _exportPdf,
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.coverLetterTemplateLabel, style: CleverTypography.label),
          const SizedBox(height: 10),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _kCoverLetterTemplates.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = _kCoverLetterTemplates[index];
                final selected = item.id == _selectedTemplate;
                return TapFeedback.scale(
                  child: GestureDetector(
                    onTap: () {
                      CleverFeedback.selection();
                      setState(() => _selectedTemplate = item.id);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? CleverColors.surfaceInverse
                            : CleverColors.surfaceRaised,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: selected
                              ? CleverColors.surfaceInverse
                              : CleverColors.borderSubtle,
                        ),
                      ),
                      child: Text(
                        item.label,
                        style: CleverTypography.label.copyWith(
                          color: selected
                              ? CleverColors.textOnDark
                              : CleverColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          _LetterPaperPreview(
            letter: _letter,
            templateId: _selectedTemplate,
            senderName: senderName,
            senderContact: [
              if (profile != null && profile.email.isNotEmpty) profile.email,
              if (profile?.phoneNumber?.isNotEmpty == true)
                profile!.phoneNumber!,
              if (profile?.location?.isNotEmpty == true) profile!.location!,
            ].join(' · '),
          ),
          if (_letter.hasExportedPdf) ...[
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: _openExistingLocalPdf,
                child: Text(
                  l10n.coverLetterOpenPdf,
                  style: CleverTypography.bodyStrong.copyWith(
                    color: CleverColors.textLink,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: TapFeedback.scale(
        child: GestureDetector(
          onTap: () {
            CleverFeedback.tap();
            onTap();
          },
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: CleverColors.surfaceRaised,
              borderRadius: BorderRadius.circular(CleverRadius.button),
              border: Border.all(color: CleverColors.borderSubtle),
            ),
            child: Icon(
              icon,
              size: 20,
              color: CleverColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _LetterPaperPreview extends StatelessWidget {
  const _LetterPaperPreview({
    required this.letter,
    required this.templateId,
    required this.senderName,
    required this.senderContact,
  });

  final CoverLetter letter;
  final String templateId;
  final String senderName;
  final String senderContact;

  @override
  Widget build(BuildContext context) {
    final isWarm = templateId == 'warm';
    final isTeal = templateId == 'teal';
    final isExecutive = templateId == 'executive';
    final paperColor = isWarm ? const Color(0xFFFDFBF7) : Colors.white;
    final accentColor = switch (templateId) {
      'warm' => const Color(0xFF8D6E63),
      'teal' => const Color(0xFF6BB2B1),
      'executive' => const Color(0xFF000000),
      _ => const Color(0xFF2D2D2D),
    };

    return Container(
      decoration: BoxDecoration(
        color: paperColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CleverColors.borderSubtle),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14282B4A),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isTeal)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              decoration: const BoxDecoration(
                color: Color(0xFF1B2432),
                border: Border(
                  bottom: BorderSide(color: Color(0xFF6BB2B1), width: 3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    senderName.toUpperCase(),
                    style: CleverTypography.h4.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    letter.jobTitle.toUpperCase(),
                    style: CleverTypography.micro.copyWith(
                      color: const Color(0xFF6BB2B1),
                    ),
                  ),
                  if (senderContact.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      senderContact,
                      style: CleverTypography.micro.copyWith(
                        color: const Color(0xFFE2E8F0),
                      ),
                    ),
                  ],
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: accentColor,
                    width: isExecutive ? 2.5 : 1.2,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    senderName.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: CleverTypography.h4.copyWith(
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                  if (senderContact.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      senderContact,
                      textAlign: TextAlign.center,
                      style: CleverTypography.micro.copyWith(
                        color: const Color(0xFF555555),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (letter.company?.isNotEmpty == true ||
                    letter.recipientName?.isNotEmpty == true) ...[
                  if (letter.recipientName?.isNotEmpty == true)
                    Text(
                      letter.recipientName!,
                      style: CleverTypography.label.copyWith(
                        color: const Color(0xFF1A1A1A),
                      ),
                    ),
                  if (letter.company?.isNotEmpty == true)
                    Text(
                      letter.company!,
                      style: CleverTypography.caption.copyWith(
                        color: const Color(0xFF555555),
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
                Container(
                  width: double.infinity,
                  padding: isWarm || isTeal
                      ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
                      : const EdgeInsets.only(bottom: 6),
                  decoration: isWarm
                      ? BoxDecoration(
                          color: const Color(0xFFEFEBE9),
                          border: Border(
                            left: BorderSide(color: accentColor, width: 3),
                          ),
                        )
                      : isTeal
                      ? BoxDecoration(
                          border: Border(
                            left: BorderSide(color: accentColor, width: 3),
                          ),
                        )
                      : const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Color(0xFFD9D9D9)),
                          ),
                        ),
                  child: Text(
                    letter.subject,
                    style: CleverTypography.label.copyWith(
                      color: const Color(0xFF1A1A1A),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  letter.salutation,
                  style: CleverTypography.bodySm.copyWith(
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  letter.opening,
                  style: CleverTypography.caption.copyWith(
                    color: const Color(0xFF2D2D2D),
                    height: 1.55,
                  ),
                ),
                for (final p in letter.bodyParagraphs) ...[
                  const SizedBox(height: 10),
                  Text(
                    p,
                    style: CleverTypography.caption.copyWith(
                      color: const Color(0xFF2D2D2D),
                      height: 1.55,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  letter.closing,
                  style: CleverTypography.caption.copyWith(
                    color: const Color(0xFF2D2D2D),
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  letter.signOff,
                  style: CleverTypography.caption.copyWith(
                    color: const Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  senderName,
                  style: CleverTypography.label.copyWith(
                    color: const Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
