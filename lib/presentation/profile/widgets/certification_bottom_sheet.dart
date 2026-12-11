import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../domain/entities/certification.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../common/widgets/clever/clever_dictate_panel.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import 'profile_entry_sheet.dart';

/// Add/edit certification form — Clever cream sheet with ketik/dikte.
class CertificationBottomSheet extends ConsumerStatefulWidget {
  final Certification? existing;

  const CertificationBottomSheet({super.key, this.existing});

  static Future<Certification?> show(
    BuildContext context, {
    Certification? existing,
  }) => showProfileEntrySheet<Certification>(
    context,
    child: CertificationBottomSheet(existing: existing),
  );

  @override
  ConsumerState<CertificationBottomSheet> createState() =>
      _CertificationBottomSheetState();
}

class _CertificationBottomSheetState
    extends ConsumerState<CertificationBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _issuerController;
  late TextEditingController _descController;
  late DateTime _selectedDate;
  late DateTime _originalDate;
  bool _isRewriting = false;
  bool _canPopNow = false;
  bool _isVoiceMode = false;

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _issuerFocus = FocusNode();
  final FocusNode _descFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name);
    _issuerController = TextEditingController(text: widget.existing?.issuer);
    _descController = TextEditingController(text: widget.existing?.description);
    _selectedDate = widget.existing?.date ?? DateTime.now();
    _originalDate = _selectedDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _issuerController.dispose();
    _descController.dispose();
    _nameFocus.dispose();
    _issuerFocus.dispose();
    _descFocus.dispose();
    super.dispose();
  }

  bool get _isDirty {
    return _nameController.text != (widget.existing?.name ?? '') ||
        _issuerController.text != (widget.existing?.issuer ?? '') ||
        _descController.text != (widget.existing?.description ?? '') ||
        _selectedDate != _originalDate;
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
      if (_nameController.text.trim().isEmpty ||
          _issuerController.text.trim().isEmpty ||
          _descController.text.trim().isEmpty) {
        setState(() => _isVoiceMode = false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _formKey.currentState?.validate();
        });
        return;
      }
    }
    if (_formKey.currentState!.validate()) {
      final cert = Certification(
        id:
            widget.existing?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        issuer: _issuerController.text,
        description: _descController.text,
        date: _selectedDate,
        fingerprint: widget.existing?.fingerprint,
      );
      setState(() => _canPopNow = true);
      Navigator.pop(context, cert);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1960),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _rewriteDescription() async {
    if (_descController.text.isNotEmpty) {
      setState(() => _isRewriting = true);
    }
    String? instruction;
    if (_nameController.text.isNotEmpty || _issuerController.text.isNotEmpty) {
      instruction =
          "Rewrite this certification description to be professional for the ${_nameController.text} certificate${_issuerController.text.isNotEmpty ? " issued by ${_issuerController.text}" : ""}. Focus on the skills validated and the professional significance of this certification.";
    }

    final newText = await rewriteProfileEntryDescription(
      context: context,
      ref: ref,
      text: _descController.text,
      instruction: instruction,
    );
    if (!mounted) return;
    setState(() {
      if (newText != null) _descController.text = newText;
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
      title: l10n.addCertification,
      onVoiceModeChanged: (voice) => setState(() => _isVoiceMode = voice),
      onBack: _handlePop,
      onSave: _save,
      body: _isVoiceMode ? _buildDictateBody(l10n) : _buildManualBody(l10n),
    );
  }

  Widget _buildDictateBody(AppLocalizations l10n) {
    return CleverDictatePanel(
      entityType: 'certification',
      onParsed: (data) {
        setState(() {
          final name = data['name']?.toString();
          if (name != null && name.isNotEmpty) {
            _nameController.text = name;
          }
          final issuer = data['issuer']?.toString();
          if (issuer != null && issuer.isNotEmpty) {
            _issuerController.text = issuer;
          }
          final date = data['date']?.toString();
          if (date != null && date.isNotEmpty) {
            _selectedDate = _parseCertDate(date);
          }
          final description = data['description']?.toString();
          if (description != null && description.isNotEmpty) {
            _descController.text = description;
          }
        });
      },
      items: [
        CleverDictateItem(
          label: l10n.certificationName,
          captured: _nameController.text.isNotEmpty,
          onEdit: () {
            setState(() => _isVoiceMode = false);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _nameFocus.requestFocus();
            });
          },
        ),
        CleverDictateItem(
          label: l10n.issuer,
          captured: _issuerController.text.isNotEmpty,
          onEdit: () {
            setState(() => _isVoiceMode = false);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _issuerFocus.requestFocus();
            });
          },
        ),
        CleverDictateItem(
          label: l10n.dateLabel,
          captured: true,
          onEdit: () {
            setState(() => _isVoiceMode = false);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _selectDate(context);
            });
          },
        ),
        CleverDictateItem(
          label: l10n.shortDescription,
          captured: _descController.text.isNotEmpty,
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
    final dateLabel =
        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CleverTextField(
          controller: _nameController,
          focusNode: _nameFocus,
          hintText: l10n.certificationName,
          surface: CleverFieldSurface.inset,
          textInputAction: TextInputAction.next,
          validator: (v) => v!.isEmpty ? l10n.requiredField : null,
        ),
        const SizedBox(height: CleverSpacing.space16),
        CleverTextField(
          controller: _issuerController,
          focusNode: _issuerFocus,
          hintText: l10n.issuer,
          surface: CleverFieldSurface.inset,
          textInputAction: TextInputAction.next,
          validator: (v) => v!.isEmpty ? l10n.requiredField : null,
        ),
        const SizedBox(height: CleverSpacing.space16),
        // Single date row per staging ("dd/mm/yy").
        InkWell(
          onTap: () => _selectDate(context),
          borderRadius: BorderRadius.circular(CleverRadius.button),
          child: Container(
            height: CleverSizes.field,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(CleverRadius.button),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 19,
                  color: CleverColors.textPrimary,
                ),
                const SizedBox(width: 12),
                Text(
                  dateLabel,
                  style: CleverTypography.bodyStrong.copyWith(
                    color: CleverColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: CleverSpacing.space16),
        ProfileDescriptionHeader(
          label: l10n.shortDescription,
          isRewriting: _isRewriting,
          onRewrite: _rewriteDescription,
        ),
        const SizedBox(height: CleverSpacing.space8),
        CleverTextField(
          controller: _descController,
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

DateTime _parseCertDate(String raw) {
  final dateStr = raw.trim();
  if (RegExp(r'^\d{4}-\d{2}$').hasMatch(dateStr)) {
    final parsed = DateTime.tryParse('$dateStr-01');
    if (parsed != null) return parsed;
  }
  return DateTime.tryParse(dateStr) ?? DateTime.now();
}
