import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/custom_snackbar.dart';
import '../../../../domain/entities/certification.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../common/widgets/clever/clever_entry_list.dart';
import '../../../profile/widgets/certification_bottom_sheet.dart';
import '../../providers/onboarding_provider.dart';
import 'clever_list_step_widgets.dart';

/// Panel page 4 — certifications. List/empty/dynamic-label pattern.
class CleverCertificationStep extends ConsumerWidget {
  const CleverCertificationStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final certifications = ref.watch(
      onboardingFormProvider.select((s) => s.formData.certifications),
    );
    final dateFormat = DateFormat('MMM yyyy');

    return CleverPanelListStep(
      title: l10n.certificationTitle,
      subtitle: l10n.cleverCertificationSubtitle,
      isEmpty: certifications.isEmpty,
      emptyPrompt: l10n.cleverEmptyCertificationPrompt,
      onAdd: () => _addCertification(context, certifications, ref),
      onNext: onNext,
      child: CleverPanelEntryList(
        itemCount: certifications.length,
        rowBuilder: (index) {
          final cert = certifications[index];
          return CleverEntryRow(
            title: cert.name,
            subtitle: '${cert.issuer} · ${dateFormat.format(cert.date)}',
            onTap: () => _editCertification(
              context,
              ref,
              certifications,
              index,
              cert,
            ),
            onLongPress: () => _deleteCertification(
              context,
              ref,
              certifications,
              index,
              cert.name,
            ),
          );
        },
      ),
    );
  }

  Future<void> _addCertification(
    BuildContext context,
    List<Certification> certifications,
    WidgetRef ref,
  ) => _editCertification(context, ref, certifications, null, null);

  Future<void> _editCertification(
    BuildContext context,
    WidgetRef ref,
    List<Certification> certifications,
    int? index,
    Certification? existing,
  ) async {
    final result = await CertificationBottomSheet.show(
      context,
      existing: existing,
    );
    if (result == null || !context.mounted) return;

    final notifier = ref.read(onboardingFormProvider.notifier);
    final updated = [...certifications];

    if (index == null) {
      // Legacy parity: warn instead of adding an identical entry.
      final isDuplicate = updated.any(
        (cert) =>
            cert.name.toLowerCase() == result.name.toLowerCase() &&
            cert.issuer.toLowerCase() == result.issuer.toLowerCase(),
      );
      if (isDuplicate) {
        CustomSnackBar.showWarning(
          context,
          AppLocalizations.of(context)!.cvDataExists,
        );
        return;
      }
      updated.add(result);
    } else {
      updated[index] = result;
    }
    notifier.updateCertifications(updated);
  }

  Future<void> _deleteCertification(
    BuildContext context,
    WidgetRef ref,
    List<Certification> certifications,
    int index,
    String title,
  ) async {
    final confirmed = await confirmPanelItemDelete(
      context,
      title: AppLocalizations.of(context)!.cleverDeleteCertificationTitle,
      message: title,
    );
    if (!confirmed) return;

    final updated = [...certifications]..removeAt(index);
    ref.read(onboardingFormProvider.notifier).updateCertifications(updated);
  }
}
