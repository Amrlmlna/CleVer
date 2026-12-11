import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../domain/entities/user_profile.dart';
import '../../common/widgets/clever/clever_dictate_panel.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import 'profile_entry_sheet.dart';

/// Add/edit experience form — the Clever cream sheet with the ketik/dikte
/// toggle. Dictate reuses the speech + /cv/parse-entity machinery; the
/// manual (ketik) tab keeps the legacy fields until its restyle pass.
class ExperienceBottomSheet extends ConsumerStatefulWidget {
  final Experience? existing;

  const ExperienceBottomSheet({super.key, this.existing});

  static Future<Experience?> show(
    BuildContext context, {
    Experience? existing,
  }) => showProfileEntrySheet<Experience>(
    context,
    child: ExperienceBottomSheet(existing: existing),
  );

  @override
  ConsumerState<ExperienceBottomSheet> createState() =>
      _ExperienceBottomSheetState();
}

class _ExperienceBottomSheetState extends ConsumerState<ExperienceBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _companyCtrl;
  late TextEditingController _startCtrl;
  late TextEditingController _endCtrl;
  late TextEditingController _descCtrl;

  bool _isRewriting = false;
  bool _canPopNow = false;
  bool _isVoiceMode = false;

  final FocusNode _titleFocus = FocusNode();
  final FocusNode _companyFocus = FocusNode();
  final FocusNode _descFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.jobTitle);
    _companyCtrl = TextEditingController(text: widget.existing?.companyName);
    _startCtrl = TextEditingController(text: widget.existing?.startDate);
    _endCtrl = TextEditingController(text: widget.existing?.endDate);
    _descCtrl = TextEditingController(text: widget.existing?.description);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _companyCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    _descCtrl.dispose();
    _titleFocus.dispose();
    _companyFocus.dispose();
    _descFocus.dispose();
    super.dispose();
  }

  bool get _isDirty {
    return _titleCtrl.text != (widget.existing?.jobTitle ?? '') ||
        _companyCtrl.text != (widget.existing?.companyName ?? '') ||
        _startCtrl.text != (widget.existing?.startDate ?? '') ||
        _endCtrl.text != (widget.existing?.endDate ?? '') ||
        _descCtrl.text != (widget.existing?.description ?? '');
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
      if (_titleCtrl.text.trim().isEmpty ||
          _companyCtrl.text.trim().isEmpty ||
          _startCtrl.text.trim().isEmpty ||
          _descCtrl.text.trim().isEmpty) {
        setState(() => _isVoiceMode = false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _formKey.currentState?.validate();
        });
        return;
      }
    }
    if (_formKey.currentState!.validate()) {
      final exp = Experience(
        id:
            widget.existing?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        jobTitle: _titleCtrl.text,
        companyName: _companyCtrl.text,
        startDate: _startCtrl.text,
        endDate: _endCtrl.text.isEmpty ? null : _endCtrl.text,
        description: _descCtrl.text,
        fingerprint: widget.existing?.fingerprint,
      );
      setState(() => _canPopNow = true);
      Navigator.pop(context, exp);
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
    if (_titleCtrl.text.isNotEmpty || _companyCtrl.text.isNotEmpty) {
      instruction =
          "Rewrite this job description to be high-impact and professional for a ${_titleCtrl.text} role${_companyCtrl.text.isNotEmpty ? " at ${_companyCtrl.text}" : ""}. Use the Google XYZ formula (Accomplished X by Y doing Z) and strong action verbs.";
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
      title: widget.existing == null
          ? l10n.addExperience
          : l10n.editExperienceTitle,
      onVoiceModeChanged: (voice) => setState(() => _isVoiceMode = voice),
      onBack: _handlePop,
      onSave: _save,
      body: _isVoiceMode ? _buildDictateBody(l10n) : _buildManualBody(l10n),
    );
  }

  Widget _buildDictateBody(AppLocalizations l10n) {
    return CleverDictatePanel(
      entityType: 'experience',
      onParsed: (data) {
        setState(() {
          void apply(String? value, TextEditingController controller) {
            if (value != null && value.isNotEmpty) {
              controller.text = value;
            }
          }

          apply(data['jobTitle']?.toString(), _titleCtrl);
          apply(data['companyName']?.toString(), _companyCtrl);
          apply(data['startDate']?.toString(), _startCtrl);
          apply(data['endDate']?.toString(), _endCtrl);
          apply(data['description']?.toString(), _descCtrl);
        });
      },
      items: [
        CleverDictateItem(
          label: l10n.jobTitle,
          captured: _titleCtrl.text.isNotEmpty,
          onEdit: () {
            setState(() => _isVoiceMode = false);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _titleFocus.requestFocus();
            });
          },
        ),
        CleverDictateItem(
          label: l10n.company,
          captured: _companyCtrl.text.isNotEmpty,
          onEdit: () {
            setState(() => _isVoiceMode = false);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _companyFocus.requestFocus();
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
          label: l10n.shortDescription,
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

  Widget _buildManualBody(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CleverTextField(
          controller: _titleCtrl,
          focusNode: _titleFocus,
          hintText: l10n.jobTitle,
          surface: CleverFieldSurface.inset,
          textInputAction: TextInputAction.next,
          validator: (v) => v!.isEmpty ? l10n.requiredField : null,
        ),
        const SizedBox(height: CleverSpacing.space16),
        CleverTextField(
          controller: _companyCtrl,
          focusNode: _companyFocus,
          hintText: l10n.company,
          surface: CleverFieldSurface.inset,
          textInputAction: TextInputAction.next,
          validator: (v) => v!.isEmpty ? l10n.requiredField : null,
        ),
        const SizedBox(height: CleverSpacing.space16),
        Row(
          children: [
            Expanded(
              child: _LegacyDateField(
                controller: _startCtrl,
                hint: l10n.selectDate,
                icon: Icons.calendar_today,
                onTap: () => _pickDate(_startCtrl),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _LegacyDateField(
                controller: _endCtrl,
                hint: l10n.untilNow,
                icon: Icons.event,
                onTap: () => _pickDate(_endCtrl),
                onClear: () => setState(() => _endCtrl.clear()),
              ),
            ),
          ],
        ),
        const SizedBox(height: CleverSpacing.space16),
        ProfileDescriptionHeader(
          label: l10n.shortDescription,
          isRewriting: _isRewriting,
          onRewrite: _rewriteDescription,
        ),
        const SizedBox(height: CleverSpacing.space8),
        CleverTextField(
          controller: _descCtrl,
          focusNode: _descFocus,
          hintText: l10n.descriptionHint,
          surface: CleverFieldSurface.inset,
          maxLines: 4,
          validator: (v) => v!.isEmpty ? l10n.requiredField : null,
        ),
      ],
    );
  }
}

/// Interim date field for the manual tab (restyled with the tab pass).
class _LegacyDateField extends StatelessWidget {
  const _LegacyDateField({
    required this.controller,
    required this.hint,
    required this.icon,
    required this.onTap,
    this.onClear,
    this.validator,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return CleverTextField(
      controller: controller,
      hintText: hint,
      surface: CleverFieldSurface.inset,
      prefixIcon: icon,
      suffixIcon: (onClear != null && controller.text.isNotEmpty)
          ? IconButton(
              icon: const Icon(Icons.close_rounded, size: 18),
              onPressed: onClear,
            )
          : null,
      readOnly: true,
      onTap: onTap,
      validator: validator,
    );
  }
}
