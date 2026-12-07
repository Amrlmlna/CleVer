import 'package:flutter/material.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_pill.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import '../../common/widgets/clever_page_header.dart';
import '../../common/widgets/success_bottom_sheet.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../core/config/api_config.dart';
import '../../../core/utils/custom_snackbar.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _formKey = GlobalKey<FormState>();
  String _feedbackType = 'Saran Fitur';
  final _msgController = TextEditingController();
  final _contactController = TextEditingController();
  bool _isLoading = false;

  late List<String> _types;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _types = [
      AppLocalizations.of(context)!.bugReport,
      AppLocalizations.of(context)!.featureRequest,
      AppLocalizations.of(context)!.question,
      AppLocalizations.of(context)!.other,
    ];
    if (!_types.contains(_feedbackType)) {
      _feedbackType = _types.first;
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    var submitted = false;
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/feedback'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'type': _feedbackType,
              'message': _msgController.text.trim(),
              'contact': _contactController.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 15));

      submitted = response.statusCode == 200 || response.statusCode == 201;
      if (!submitted) {
        debugPrint('Feedback API Error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Feedback Network Error: $e');
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!submitted) {
      CustomSnackBar.showError(
        context,
        AppLocalizations.of(context)!.errorGeneric,
      );
      return;
    }

    AnalyticsService().trackEvent(
      'feedback_sent',
      properties: {'type': _feedbackType},
    );

    SuccessBottomSheet.show(
      context: context,
      title: AppLocalizations.of(context)!.thankYou,
      message: AppLocalizations.of(context)!.feedbackThanksMessage,
      onConfirm: () => Navigator.pop(context),
    );
  }

  @override
  void dispose() {
    _msgController.dispose();
    _contactController.dispose();
    super.dispose();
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
            CleverPageHeader(title: l10n.sendFeedback, showBack: true),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.howCanWeHelp,
                    style: CleverTypography.h3.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space8),
                  Text(
                    l10n.feedbackSubtitle,
                    style: CleverTypography.body.copyWith(
                      color: CleverColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space24),
                  Text(
                    l10n.category,
                    style: CleverTypography.bodyStrong.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space12),
                  Wrap(
                    spacing: CleverSpacing.space8,
                    runSpacing: CleverSpacing.space8,
                    children: _types
                        .map(
                          (type) => CleverPill(
                            label: type,
                            selected: _feedbackType == type,
                            dense: true,
                            onTap: () => setState(() => _feedbackType = type),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: CleverSpacing.space24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: CleverColors.surfaceSelected,
                      borderRadius: BorderRadius.circular(CleverRadius.card),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CleverTextField(
                            controller: _msgController,
                            hintText: l10n.messageDetail,
                            surface: CleverFieldSurface.raised,
                            maxLines: 5,
                            validator: (v) =>
                                (v == null || v.trim().length < 5)
                                ? l10n.writeSomething
                                : null,
                          ),
                          const SizedBox(height: CleverSpacing.space16),
                          CleverTextField(
                            controller: _contactController,
                            hintText: l10n.contactHint,
                            surface: CleverFieldSurface.raised,
                          ),
                          const SizedBox(height: CleverSpacing.space24),
                          CleverButton(
                            label: l10n.sendFeedback,
                            busy: _isLoading,
                            onTap: _isLoading ? null : _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
