import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../common/widgets/clever/clever_button.dart';

/// The "tambah" action sheet (staging 783:1941): the section sheet's
/// header "+" opens it; "dari career bank" continues into the picker,
/// "buat baru" into the existing form sheet. Both callbacks fire after
/// this sheet closes so the next sheet stacks on top of the section one.
class TambahSheet {
  static Future<void> show(
    BuildContext context, {
    required VoidCallback onPickFromBank,
    required VoidCallback onCreateNew,
  }) {
    final l10n = AppLocalizations.of(context)!;

    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 47,
                  height: 4,
                  decoration: BoxDecoration(
                    color: CleverColors.surfaceInverse,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.tambahTitle,
                style: CleverTypography.h3.copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              _OptionCard(
                title: l10n.tambahFromBank,
                subtitle: l10n.tambahFromBankSubtitle,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  onPickFromBank();
                },
              ),
              const SizedBox(height: 12),
              _OptionCard(
                title: l10n.tambahCreateNew,
                subtitle: l10n.tambahCreateNewSubtitle,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  onCreateNew();
                },
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: CleverColors.textSecondary,
                  textStyle: CleverTypography.bodyStrong,
                ),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({required this.title, required this.subtitle, required this.onTap});

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: CleverColors.surfaceSelected,
          borderRadius: BorderRadius.circular(CleverRadius.field),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: CleverTypography.h3.copyWith(
                color: CleverColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: CleverTypography.bodySm.copyWith(
                color: CleverColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The career-bank picker (staging 783:2064): unused bank entries with
/// circle checkboxes — checking stages, "simpan" commits into the CV draft
/// (approved semantics). Lists unused entries only; when nothing is unused
/// or the bank section is empty, a stay-in-flow empty state is shown, with
/// the "buat baru" escape hatch when the bank itself is empty.
class BankPickerSheet<T> {
  static Future<void> show<T>(
    BuildContext context, {
    required List<T> bank,
    required bool Function(T item) isUsed,
    required String Function(T item) titleOf,
    required String Function(T item) metaOf,
    required ValueChanged<List<T>> onCommit,
    required String emptyMessage,
    VoidCallback? onCreateNew,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final unused = bank.where((b) => !isUsed(b)).toList();
    final selectedIndexes = <int>{};

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.88,
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: StatefulBuilder(
            builder: (sheetContext, setSheetState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  Container(
                    width: 47,
                    height: 4,
                    decoration: BoxDecoration(
                      color: CleverColors.surfaceInverse,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 12, 20, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.tambahFromBank,
                            style: CleverTypography.h2.copyWith(
                              color: CleverColors.textPrimary,
                            ),
                          ),
                        ),
                        _CloseButton(
                          onTap: () => Navigator.of(sheetContext).pop(),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 8, 32, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.pickerSubtitle,
                        style: CleverTypography.bodySm.copyWith(
                          color: CleverColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (unused.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
                      child: Column(
                        children: [
                          Text(
                            emptyMessage,
                            style: CleverTypography.bodySm.copyWith(
                              color: CleverColors.textSecondary,
                            ),
                          ),
                          if (onCreateNew != null) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: CleverButton(
                                label: l10n.tambahCreateNew,
                                onTap: () {
                                  Navigator.of(sheetContext).pop();
                                  onCreateNew();
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  else ...[
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(32, 0, 32, 16),
                        child: Column(
                          children: [
                            for (var i = 0; i < unused.length; i++)
                              _PickerRow(
                                title: titleOf(unused[i]),
                                meta: metaOf(unused[i]),
                                selected: selectedIndexes.contains(i),
                                onToggle: () => setSheetState(() {
                                  selectedIndexes.contains(i)
                                      ? selectedIndexes.remove(i)
                                      : selectedIndexes.add(i);
                                }),
                              ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
                      child: SizedBox(
                        width: double.infinity,
                        child: CleverButton(
                          label: l10n.save,
                          onTap: () {
                            final picked = [
                              for (var i = 0; i < unused.length; i++)
                                if (selectedIndexes.contains(i)) unused[i],
                            ];
                            Navigator.of(sheetContext).pop();
                            if (picked.isNotEmpty) onCommit(picked);
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.title,
    required this.meta,
    required this.selected,
    required this.onToggle,
  });

  final String title;
  final String meta;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final hasMeta = meta.trim().isNotEmpty;

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onToggle,
        child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: CleverColors.surfaceSelected,
          borderRadius: BorderRadius.circular(CleverRadius.field),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: CleverTypography.h4.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  if (hasMeta) ...[
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      style: CleverTypography.bodySm.copyWith(
                        color: CleverColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? CleverColors.surfaceInverse : null,
                border: selected
                    ? null
                    : Border.all(color: CleverColors.borderSubtle, width: 1.5),
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: CleverColors.textOnInverse,
                    )
                  : null,
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context)!.close,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: CleverColors.surfaceSelected,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.close_rounded,
          size: 18,
          color: CleverColors.textPrimary,
        ),
      ),
      ),
    );
  }
}
