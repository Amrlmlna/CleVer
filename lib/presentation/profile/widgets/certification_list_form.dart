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

  /// Replaces the header "+" flow (e.g. the review flow's tambah action
  /// sheet). Null keeps the default add-sheet behavior.
  final VoidCallback? onAddOverride;

  /// Optional copy overrides for the long-press confirm — see
  /// ExperienceListForm.
  final String? removeConfirmTitle;
  final String? removeConfirmAction;

  /// Fired after a removal is actually applied (see ExperienceListForm).
  final VoidCallback? onRemoveConfirmed;

  const CertificationListForm({
    super.key,
    required this.certifications,
    required this.onChanged,
    this.onAddOverride,
    this.removeConfirmTitle,
    this.removeConfirmAction,
    this.onRemoveConfirmed,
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
      title: removeConfirmTitle ?? l10n.cleverDeleteCertificationTitle,
      message: certifications[index].name,
      confirmLabel: removeConfirmAction ?? l10n.cleverConfirmDelete,
      discardLabel: l10n.cancel,
    );
    if (confirmed != true || !context.mounted) return;

    final newList = List<Certification>.from(certifications);
    newList.removeAt(index);
    onChanged(newList);
    onRemoveConfirmed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CleverListHeader(
          surface: CleverEntrySurface.canvas,
          onAdd: onAddOverride ?? () => _editCertification(context),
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
