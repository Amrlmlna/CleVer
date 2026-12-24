import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../data/datasources/ocr_datasource.dart';
import '../../../../domain/entities/subject.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/utils/auth_guard.dart';
import '../../../common/widgets/clever/clever_button.dart';
import '../../../common/widgets/clever/clever_sheet.dart';
import '../../../common/widgets/clever/clever_text_field.dart';
import '../../../common/widgets/clever/clever_import_loading_screen.dart';
import '../../../cv/providers/cv_generation_provider.dart';
import '../../../common/widgets/clever/clever_media_sheet.dart';

/// "mata kuliah / pelajaran" section per staging: header + small midnight
/// add button, and the total-count row. Tapping either opens the add /
/// manage sheet. KHS scan (camera/gallery/PDF → OCR → parse-study-card)
/// preserved from the legacy StudyCardScanner.
class CleverSubjectsSection extends StatelessWidget {
  const CleverSubjectsSection({
    super.key,
    required this.subjects,
    required this.onChanged,
    required this.onScanResult,
  });

  final List<Subject> subjects;
  final ValueChanged<List<Subject>> onChanged;
  final void Function({String? gpa, required List<Subject> subjects})
  onScanResult;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.academicSubjects,
                style: CleverTypography.bodyStrong.copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _showSheet(context),
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 28,
                height: 28,
                child: const Icon(
                  Icons.add,
                  size: 20,
                  color: CleverColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: CleverSpacing.space12),
        InkWell(
          onTap: () => _showSheet(context),
          borderRadius: BorderRadius.circular(CleverRadius.button),
          child: Container(
            height: 51,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(CleverRadius.button),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.archive_outlined,
                  size: 16,
                  color: CleverColors.textPrimary,
                ),
                const SizedBox(width: CleverSpacing.space12),
                Text(
                  l10n.total,
                  style: CleverTypography.body.copyWith(
                    color: CleverColors.textPrimary.withValues(alpha: 0.6),
                  ),
                ),
                const Spacer(),
                Text(
                  '${subjects.length}',
                  style: CleverTypography.bodyStrong.copyWith(
                    color: CleverColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: CleverColors.bgCanvas,
      isDismissible: true,
      enableDrag: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
        ),
        child: CleverSubjectsSheet(
          subjects: subjects,
          onChanged: onChanged,
          onScanResult: onScanResult,
        ),
      ),
    );
  }
}

/// Add/manage sheet: existing subjects (removable), the add form, and the
/// KHS scan entry point.
class CleverSubjectsSheet extends ConsumerStatefulWidget {
  const CleverSubjectsSheet({
    super.key,
    required this.subjects,
    required this.onChanged,
    required this.onScanResult,
  });

  final List<Subject> subjects;
  final ValueChanged<List<Subject>> onChanged;
  final void Function({String? gpa, required List<Subject> subjects})
  onScanResult;

  @override
  ConsumerState<CleverSubjectsSheet> createState() =>
      _CleverSubjectsSheetState();
}

class _CleverSubjectsSheetState extends ConsumerState<CleverSubjectsSheet> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _gradeCtrl = TextEditingController();
  late List<Subject> _subjects;

  @override
  void initState() {
    super.initState();
    _subjects = List<Subject>.from(widget.subjects);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _gradeCtrl.dispose();
    super.dispose();
  }

  void _addSubject() {
    final l10n = AppLocalizations.of(context)!;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      CustomSnackBar.showWarning(context, l10n.requiredField);
      return;
    }

    final isDuplicate = _subjects.any(
      (s) => s.name.trim().toLowerCase() == name.toLowerCase(),
    );
    if (isDuplicate) {
      CustomSnackBar.showWarning(context, l10n.cvDataExists);
      return;
    }

    final updated = [
      ..._subjects,
      Subject(
        name: name,
        grade: _gradeCtrl.text.isEmpty ? null : _gradeCtrl.text,
        description: _descCtrl.text.isEmpty ? null : _descCtrl.text,
      ),
    ];
    setState(() => _subjects = updated);
    widget.onChanged(List<Subject>.from(updated));

    _nameCtrl.clear();
    _descCtrl.clear();
    _gradeCtrl.clear();
  }

  void _removeSubject(int index) {
    final updated = List<Subject>.from(_subjects)..removeAt(index);
    setState(() => _subjects = updated);
    widget.onChanged(List<Subject>.from(updated));
  }

  /// KHS scan — same OCR → parse-study-card flow, on the staging import
  /// loading screen. "batal" only dismisses the screen; the scan keeps
  /// running and its result still lands.
  Future<void> _scanKHS(ImageSource? source) async {
    if (Firebase.apps.isNotEmpty && !AuthGuard.check(context)) return;
    final l10n = AppLocalizations.of(context)!;
    final ocrService = OCRDataSource();
    CleverImportLoadingHandle? loading;

    try {
      void showLoading() {
        if (loading != null || !mounted) return;
        loading = CleverImportLoadingScreen.push(
          context,
          messages: [
            l10n.importKhsScanning,
            l10n.importKhsReadingCourses,
            l10n.importKhsExtractingGrades,
            l10n.importKhsOrganizing,
          ],
        );
      }

      final String? text;
      if (source != null) {
        text = await ocrService.extractTextFromImage(source);
      } else {
        text = await ocrService.extractTextFromPDF();
      }

      if (!mounted) return;

      if (text == null || text.isEmpty) {
        return;
      }

      showLoading();

      final repository = ref.read(cvRepositoryProvider);
      final result = await repository.parseStudyCard(text);

      loading?.dismiss();
      loading = null;

      if (!mounted) return;

      final existingNames = _subjects
          .map((s) => s.name.trim().toLowerCase())
          .toSet();
      final merged = List<Subject>.from(_subjects);
      for (final s in result.subjects) {
        final key = s.name.trim().toLowerCase();
        if (key.isNotEmpty && existingNames.add(key)) {
          merged.add(s);
        }
      }
      setState(() => _subjects = merged);
      widget.onScanResult(gpa: result.gpa, subjects: result.subjects);
    } catch (e) {
      loading?.dismiss();
      loading = null;
      if (mounted) {
        CustomSnackBar.showError(context, '${l10n.unknownError}: $e');
      }
    } finally {
      loading?.dismiss();
      ocrService.dispose();
    }
  }

  /// Same staging sheet as the CV import (method choice) scan entry —
  /// handle, centred title + subtitle, upload photo / file cards.
  void _showScanOptions(BuildContext sheetContext) {
    if (Firebase.apps.isNotEmpty && !AuthGuard.check(sheetContext)) return;
    final l10n = AppLocalizations.of(context)!;

    showCleverMediaSheet(
      sheetContext,
      title: l10n.scanKHSTitle,
      subtitle: l10n.scanKHSMessage,
      onPickImage: _scanKHS,
      onPickFile: () => _scanKHS(null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(31, 12, 33, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const CleverSheetHandle(),
                  const SizedBox(height: CleverSpacing.space16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.addSubject,
                          style: CleverTypography.h3.copyWith(
                            color: CleverColors.textPrimary,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _showScanOptions(context),
                        behavior: HitTestBehavior.opaque,
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.document_scanner_outlined,
                            size: 24,
                            color: CleverColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              height: 1,
              color: CleverColors.borderSubtle.withValues(alpha: 0.35),
            ),
            Flexible(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(31, 16, 33, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_subjects.isNotEmpty) ...[
                      for (var i = 0; i < _subjects.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: CleverSpacing.space8,
                          ),
                          child: _SubjectRow(
                            subject: _subjects[i],
                            onDelete: () => _removeSubject(i),
                          ),
                        ),
                      const SizedBox(height: CleverSpacing.space8),
                    ],
                    CleverTextField(
                      controller: _nameCtrl,
                      hintText: l10n.subjectName,
                      surface: CleverFieldSurface.inset,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: CleverSpacing.space12),
                    CleverTextField(
                      controller: _descCtrl,
                      hintText: l10n.whatDidYouLearn,
                      surface: CleverFieldSurface.inset,
                      maxLines: 2,
                    ),
                    const SizedBox(height: CleverSpacing.space12),
                    CleverTextField(
                      controller: _gradeCtrl,
                      hintText: l10n.gradeOptional,
                      surface: CleverFieldSurface.inset,
                      textInputAction: TextInputAction.done,
                    ),
                  ],
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: CleverColors.bgCanvas,
                border: Border(
                  top: BorderSide(
                    color: CleverColors.borderSubtle.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(31, 12, 33, 20),
              child: CleverButton(label: l10n.add, onTap: _addSubject),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({required this.subject, required this.onDelete});

  final Subject subject;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.button),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              subject.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CleverTypography.bodyStrong.copyWith(
                color: CleverColors.textPrimary,
              ),
            ),
          ),
          if (subject.grade != null) ...[
            const SizedBox(width: CleverSpacing.space8),
            Text(
              subject.grade!,
              style: CleverTypography.micro.copyWith(
                color: CleverColors.textPrimary,
              ),
            ),
          ],
          const SizedBox(width: CleverSpacing.space8),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(
              Icons.cancel,
              size: 16,
              color: CleverColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
