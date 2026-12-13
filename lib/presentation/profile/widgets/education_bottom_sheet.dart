import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/utils/deduplication_utils.dart';
import '../../../domain/entities/education.dart';
import '../../../domain/entities/subject.dart';
import '../../common/widgets/clever/clever_dictate_panel.dart';
import '../../common/widgets/clever/clever_pill.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import '../../common/widgets/university_picker.dart';
import '../../onboarding/widgets/clever_panel/clever_subjects_section.dart';
import 'profile_entry_sheet.dart';

/// Add/edit education form — Clever cream sheet with ketik/dikte toggle.
/// Courses (subjects) and KHS scan reuse CleverSubjectsSection.
class EducationBottomSheet extends ConsumerStatefulWidget {
  final Education? existing;

  const EducationBottomSheet({super.key, this.existing});

  static Future<Education?> show(BuildContext context, {Education? existing}) =>
      showProfileEntrySheet<Education>(
        context,
        child: EducationBottomSheet(existing: existing),
      );

  @override
  ConsumerState<EducationBottomSheet> createState() =>
      _EducationBottomSheetState();
}

class _EducationBottomSheetState extends ConsumerState<EducationBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _schoolCtrl;
  late TextEditingController _degreeCtrl;
  late TextEditingController _startCtrl;
  late TextEditingController _endCtrl;
  late TextEditingController _gpaCtrl;
  late TextEditingController _descCtrl;
  late List<Subject> _subjects;

  bool _isRewriting = false;
  bool _canPopNow = false;
  bool _isVoiceMode = false;

  final FocusNode _schoolFocus = FocusNode();
  final FocusNode _degreeFocus = FocusNode();
  final FocusNode _gpaFocus = FocusNode();
  final FocusNode _descFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _schoolCtrl = TextEditingController(text: widget.existing?.schoolName);
    _degreeCtrl = TextEditingController(text: widget.existing?.degree);
    _startCtrl = TextEditingController(text: widget.existing?.startDate);
    _endCtrl = TextEditingController(text: widget.existing?.endDate);
    _gpaCtrl = TextEditingController(text: widget.existing?.gpa);
    _descCtrl = TextEditingController(text: widget.existing?.description);
    _subjects = List.from(widget.existing?.subjects ?? []);
  }

  @override
  void dispose() {
    _schoolCtrl.dispose();
    _degreeCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    _gpaCtrl.dispose();
    _descCtrl.dispose();
    _schoolFocus.dispose();
    _degreeFocus.dispose();
    _gpaFocus.dispose();
    _descFocus.dispose();
    super.dispose();
  }

  bool get _isDirty {
    return _schoolCtrl.text != (widget.existing?.schoolName ?? '') ||
        _degreeCtrl.text != (widget.existing?.degree ?? '') ||
        _startCtrl.text != (widget.existing?.startDate ?? '') ||
        _endCtrl.text != (widget.existing?.endDate ?? '') ||
        _descCtrl.text != (widget.existing?.description ?? '') ||
        _gpaCtrl.text != (widget.existing?.gpa ?? '') ||
        !const ListEquality<Subject>().equals(
          _subjects,
          widget.existing?.subjects ?? const [],
        );
  }

  void _discardAndPop() {
    setState(() => _canPopNow = true);
    Navigator.pop(context);
  }

  void _handlePop() {
    if (_canPopNow) return;
    confirmProfileEntryPop(
      context,
      isDirty: _isDirty,
      onSave: _save,
      onDiscard: _discardAndPop,
    );
  }

  void _save() {
    if (_isVoiceMode) {
      if (_schoolCtrl.text.trim().isEmpty ||
          _degreeCtrl.text.trim().isEmpty ||
          _startCtrl.text.trim().isEmpty) {
        setState(() => _isVoiceMode = false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _formKey.currentState?.validate();
        });
        return;
      }
    }
    if (_formKey.currentState!.validate()) {
      final edu = Education(
        id:
            widget.existing?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        schoolName: _schoolCtrl.text,
        degree: _degreeCtrl.text,
        startDate: _startCtrl.text,
        endDate: _endCtrl.text.isEmpty ? null : _endCtrl.text,
        description: _descCtrl.text,
        gpa: _gpaCtrl.text.isEmpty ? null : _gpaCtrl.text,
        subjects: _subjects,
        fingerprint: widget.existing?.fingerprint,
      );
      setState(() => _canPopNow = true);
      Navigator.pop(context, edu);
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1960),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        controller.text = DateFormat('MMM yyyy').format(picked);
      });
    }
  }

  Future<void> _rewriteDescription() async {
    if (_descCtrl.text.isNotEmpty) {
      setState(() => _isRewriting = true);
    }
    String? instruction;
    if (_schoolCtrl.text.isNotEmpty || _degreeCtrl.text.isNotEmpty) {
      instruction =
          "Rewrite this education description to be professional for a ${_degreeCtrl.text} degree${_schoolCtrl.text.isNotEmpty ? " from ${_schoolCtrl.text}" : ""}. Focus on relevant coursework, academic achievements, and skills acquired.";
    }

    final newText = await rewriteProfileEntryDescription(
      context: context,
      ref: ref,
      text: _descCtrl.text,
      instruction: instruction,
    );
    if (!mounted) return;
    setState(() {
      if (newText != null) _descCtrl.text = newText;
      _isRewriting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ProfileEntrySheetScaffold(
      formKey: _formKey,
      canPopNow: _canPopNow,
      isVoiceMode: _isVoiceMode,
      title: l10n.addEducation,
      onVoiceModeChanged: (voice) => setState(() => _isVoiceMode = voice),
      onBack: _handlePop,
      onSave: _save,
      body: _isVoiceMode ? _buildDictateBody(l10n) : _buildManualBody(l10n),
    );
  }

  Widget _buildDictateBody(AppLocalizations l10n) {
    return CleverDictatePanel(
      entityType: 'education',
      onParsed: (data) {
        setState(() {
          void apply(String? value, TextEditingController controller) {
            if (value != null && value.isNotEmpty) {
              controller.text = value;
            }
          }

          apply(data['schoolName']?.toString(), _schoolCtrl);
          apply(data['degree']?.toString(), _degreeCtrl);
          apply(data['startDate']?.toString(), _startCtrl);
          apply(data['endDate']?.toString(), _endCtrl);
          apply(data['gpa']?.toString(), _gpaCtrl);
          apply(data['description']?.toString(), _descCtrl);
        });
      },
      items: [
        CleverDictateItem(
          label: l10n.schoolLabel,
          captured: _schoolCtrl.text.isNotEmpty,
          onEdit: () {
            setState(() => _isVoiceMode = false);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _schoolFocus.requestFocus();
            });
          },
        ),
        CleverDictateItem(
          label: l10n.degree,
          captured: _degreeCtrl.text.isNotEmpty,
          onEdit: () {
            setState(() => _isVoiceMode = false);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _degreeFocus.requestFocus();
            });
          },
        ),
        CleverDictateItem(
          label: '${l10n.startDate} & ${l10n.endDate}',
          captured: _startCtrl.text.isNotEmpty,
          onEdit: () {
            setState(() => _isVoiceMode = false);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _pickDate(_startCtrl);
            });
          },
        ),
        CleverDictateItem(
          label: l10n.educationDescriptionLabel,
          captured: _descCtrl.text.isNotEmpty,
          onEdit: () {
            setState(() => _isVoiceMode = false);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _descFocus.requestFocus();
            });
          },
        ),
      ],
    );
  }

  static const List<String> _degreeTiers = [
    'SMA/SMK',
    'D3',
    'D4',
    'S1',
    'Profesi',
    'S2',
    'S3',
  ];

  static final RegExp _leadingTierRegex = RegExp(
    r'^(?:SMA\/SMK|SMA|SMK|D1|D2|D3|D4|S1|S2|S3|Profesi)\b[\s\-·]*',
    caseSensitive: false,
  );

  void _applyDegreeTier(String tier) {
    final current = _degreeCtrl.text.trim();
    final currentTier = DeduplicationUtils.extractEducationTier(current);
    final remainder = current.replaceFirst(_leadingTierRegex, '').trim();

    final String nextText;
    if (currentTier == tier && _leadingTierRegex.hasMatch(current)) {
      nextText = remainder;
    } else {
      nextText = remainder.isEmpty ? '$tier ' : '$tier $remainder';
    }

    setState(() {
      _degreeCtrl.value = TextEditingValue(
        text: nextText,
        selection: TextSelection.collapsed(offset: nextText.length),
      );
    });
  }

  Widget _buildManualBody(AppLocalizations l10n) {
    final activeTier = DeduplicationUtils.extractEducationTier(
      _degreeCtrl.text,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UniversityPicker(controller: _schoolCtrl, focusNode: _schoolFocus),
        const SizedBox(height: CleverSpacing.space16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _degreeTiers.map((tier) {
            return CleverPill(
              label: tier,
              selected: activeTier == tier,
              dense: true,
              onTap: () => _applyDegreeTier(tier),
            );
          }).toList(),
        ),
        const SizedBox(height: CleverSpacing.space8),
        CleverTextField(
          controller: _degreeCtrl,
          focusNode: _degreeFocus,
          hintText: l10n.degree,
          surface: CleverFieldSurface.inset,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
          validator: (v) => v!.isEmpty ? l10n.requiredField : null,
        ),
        const SizedBox(height: CleverSpacing.space16),
        Row(
          children: [
            Expanded(
              child: CleverTextField(
                controller: _startCtrl,
                hintText: l10n.startDate,
                surface: CleverFieldSurface.inset,
                prefixIcon: Icons.calendar_today,
                readOnly: true,
                onTap: () => _pickDate(_startCtrl),
                validator: (v) => v!.isEmpty ? l10n.requiredField : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CleverTextField(
                controller: _endCtrl,
                hintText: l10n.untilNow,
                surface: CleverFieldSurface.inset,
                prefixIcon: Icons.event,
                suffixIcon: _endCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () => setState(() => _endCtrl.clear()),
                      )
                    : null,
                readOnly: true,
                onTap: () => _pickDate(_endCtrl),
              ),
            ),
          ],
        ),
        const SizedBox(height: CleverSpacing.space16),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: CleverTextField(
                controller: _gpaCtrl,
                focusNode: _gpaFocus,
                hintText: l10n.gpaLabel,
                surface: CleverFieldSurface.inset,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ),
            const Expanded(flex: 3, child: SizedBox()),
          ],
        ),
        const SizedBox(height: CleverSpacing.space16),
        ProfileDescriptionHeader(
          label: l10n.educationDescriptionLabel,
          isRewriting: _isRewriting,
          onRewrite: _rewriteDescription,
        ),
        const SizedBox(height: CleverSpacing.space8),
        CleverTextField(
          controller: _descCtrl,
          focusNode: _descFocus,
          hintText: l10n.educationDescriptionHint,
          surface: CleverFieldSurface.inset,
          maxLines: 3,
        ),
        const SizedBox(height: CleverSpacing.space24),
        // Courses + KHS scan — scan logic preserved from the
        // legacy SubjectListSection via the Clever section.
        CleverSubjectsSection(
          subjects: _subjects,
          onChanged: (newList) => setState(() => _subjects = newList),
          onScanResult: ({gpa, required subjects}) {
            setState(() {
              if (_gpaCtrl.text.isEmpty && gpa != null) {
                _gpaCtrl.text = gpa;
              }
              for (final newSub in subjects) {
                if (!_subjects.any(
                  (s) => s.name.toLowerCase() == newSub.name.toLowerCase(),
                )) {
                  _subjects.add(newSub);
                }
              }
            });
          },
        ),
      ],
    );
  }
}
