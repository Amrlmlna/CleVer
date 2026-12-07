import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../cv/providers/cv_download_provider.dart';
import '../widgets/style_selection_content.dart';
import '../../common/widgets/clever/clever_loading_screen.dart';

import '../../../../core/router/app_routes.dart';

import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../core/services/analytics_service.dart';

class StyleSelectionPage extends ConsumerStatefulWidget {
  const StyleSelectionPage({super.key});

  @override
  ConsumerState<StyleSelectionPage> createState() => _StyleSelectionPageState();
}

class _StyleSelectionPageState extends ConsumerState<StyleSelectionPage> {
  @override
  void initState() {
    super.initState();
    AnalyticsService().trackMomentumStep('template_selection');
  }

  Future<void> _navigateToPreview(BuildContext context) async {
    context.push(AppRoutes.createTemplatePreview);
  }

  @override
  Widget build(BuildContext context) {
    final downloadState = ref.watch(cvDownloadProvider);

    return Stack(
      children: [
        StyleSelectionContent(onExport: () => _navigateToPreview(context)),
        if (downloadState.status == DownloadStatus.generating ||
            downloadState.status == DownloadStatus.loading)
          CleverLoadingScreen(
            showBatal: false,
            messages: [
              AppLocalizations.of(context)!.processingData,
              AppLocalizations.of(context)!.applyingDesign,
              AppLocalizations.of(context)!.creatingPages,
              AppLocalizations.of(context)!.pdfVerifyingAts,
              AppLocalizations.of(context)!.finalizingPdf,
            ],
          ),
      ],
    );
  }
}
