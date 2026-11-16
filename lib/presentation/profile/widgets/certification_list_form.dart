import 'package:flutter/material.dart';
import '../../../../domain/entities/certification.dart';
import 'certification_bottom_sheet.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever/clever_entry_list.dart';

/// Career bank → certifications. Same list language as the onboarding
/// panel: title over a muted meta line, hairline rules between the entries
/// and a circled "+" to add. Tap edits, long-press deletes.
class CertificationListForm extends StatelessWidget {
  final List<Certification> certifications;
  final ValueChanged<List<Certification>> onChanged;

  const CertificationListForm({
    super.key,
    required this.certifications,
    required this.onChanged,
  });

  void _editCertification(
    BuildContext context, {
    Certification? existing,
    int? index,
  }) async {
    final result = await CertificationBottomSheet.show(
      context,
      existing: existing,
    );

    if (result != null) {
      final newList = List<Certification>.from(certifications);

      if (index != null) {
        newList[index] = result;
      } else {
        final isDuplicate = newList.any(
          (cert) =>
              cert.name.toLowerCase() == result.name.toLowerCase() &&
              cert.issuer.toLowerCase() == result.issuer.toLowerCase(),
        );

        if (isDuplicate) {
          if (context.mounted) {
            CustomSnackBar.showWarning(
              context,
              AppLocalizations.of(context)!.cvDataExists,
            );
            return;
          }
        } else {
          newList.add(result);
        }
      }

      onChanged(newList);
    }
  }

  Future<void> _removeCertification(BuildContext context, int index) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await CleverConfirmSheet.show(
      context,
      title: l10n.cleverDeleteCertificationTitle,
      message: certifications[index].name,
      confirmLabel: l10n.cleverConfirmDelete,
      discardLabel: l10n.cancel,
    );
    if (confirmed != true || !context.mounted) return;

    final newList = List<Certification>.from(certifications);
    newList.removeAt(index);
    onChanged(newList);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CleverListHeader(
          surface: CleverEntrySurface.canvas,
          onAdd: () => _editCertification(context),
        ),
        const SizedBox(height: CleverSpacing.space16),
        if (certifications.isEmpty)
          Text(
            l10n.noCertifications,
            style: CleverTypography.bodySm.copyWith(
              color: CleverColors.textSecondary,
            ),
          )
        else
          CleverEntryColumn(
            itemCount: certifications.length,
            surface: CleverEntrySurface.canvas,
            rowBuilder: (index) {
              final cert = certifications[index];
              return CleverEntryRow(
                surface: CleverEntrySurface.canvas,
                title: cert.name,
                subtitle: '${cert.issuer} · ${cert.date.year}',
                onTap: () =>
                    _editCertification(context, existing: cert, index: index),
                onLongPress: () => _removeCertification(context, index),
              );
            },
          ),
      ],
    );
  }
}
