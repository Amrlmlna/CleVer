import 'package:flutter/material.dart';
import '../../common/widgets/location_picker.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'profile_photo_uploader.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/clever/clever_gender_chips.dart';
import '../../common/widgets/clever/clever_text_field.dart';

class PersonalInfoForm extends StatefulWidget {
  final TextEditingController? nameController;
  final TextEditingController? emailController;
  final TextEditingController? phoneController;
  final TextEditingController? locationController;
  final TextEditingController? birthDateController;
  final TextEditingController? genderController;
  final String? photoUrl;
  final ValueChanged<String>? onPhotoChanged;
  final ValueChanged<String>? onPhotoRefreshed;
  final bool showPhotoField;

  const PersonalInfoForm({
    super.key,
    this.nameController,
    this.emailController,
    this.phoneController,
    this.locationController,
    this.birthDateController,
    this.genderController,
    this.photoUrl,
    this.onPhotoChanged,
    this.onPhotoRefreshed,
    this.showPhotoField = true,
  });

  @override
  State<PersonalInfoForm> createState() => _PersonalInfoFormState();
}

class _PersonalInfoFormState extends State<PersonalInfoForm> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;
  late TextEditingController _birthDateController;
  late TextEditingController _genderController;

  @override
  void initState() {
    super.initState();

    _nameController = widget.nameController ?? TextEditingController();
    _emailController = widget.emailController ?? TextEditingController();
    _phoneController = widget.phoneController ?? TextEditingController();
    _locationController = widget.locationController ?? TextEditingController();
    _birthDateController =
        widget.birthDateController ?? TextEditingController();
    _genderController = widget.genderController ?? TextEditingController();
  }

  @override
  void dispose() {
    // Only dispose if we created them locally
    if (widget.nameController == null) _nameController.dispose();
    if (widget.emailController == null) _emailController.dispose();
    if (widget.phoneController == null) _phoneController.dispose();
    if (widget.locationController == null) _locationController.dispose();
    if (widget.birthDateController == null) _birthDateController.dispose();
    if (widget.genderController == null) _genderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        if (widget.showPhotoField) ...[
          ProfilePhotoUploader(
            photoUrl: widget.photoUrl,
            onPhotoChanged: widget.onPhotoChanged,
            onPhotoRefreshed: widget.onPhotoRefreshed,
          ),
          const SizedBox(height: CleverSpacing.space24),
        ],

        CleverTextField(
          controller: _nameController,
          hintText: l10n.fullName,
          surface: CleverFieldSurface.outline,
          prefixIcon: Icons.person_outline,
          validator: (v) =>
              v!.isEmpty ? AppLocalizations.of(context)!.requiredField : null,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: CleverSpacing.space16),
        CleverTextField(
          controller: _emailController,
          hintText: l10n.email,
          surface: CleverFieldSurface.outline,
          prefixIcon: Icons.email_outlined,
          validator: (v) =>
              v!.isEmpty ? AppLocalizations.of(context)!.requiredField : null,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: CleverSpacing.space16),
        CleverTextField(
          controller: _phoneController,
          hintText: l10n.phoneNumber,
          surface: CleverFieldSurface.outline,
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: CleverSpacing.space16),
        _buildBirthDateAndGender(context),
        const SizedBox(height: CleverSpacing.space16),
        LocationPicker(controller: _locationController),
      ],
    );
  }

  Widget _buildBirthDateAndGender(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _BirthDateField(
          controller: _birthDateController,
          onTap: () async {
            final now = DateTime.now();
            final date = await showDatePicker(
              context: context,
              initialDate: now.subtract(const Duration(days: 365 * 20)),
              firstDate: DateTime(1900),
              lastDate: now,
            );
            if (date != null) {
              _birthDateController.text =
                  "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
              setState(() {});
            }
          },
        ),
        const SizedBox(height: CleverSpacing.space16),
        Text(
          l10n.gender,
          style: CleverTypography.bodySm.copyWith(
            color: CleverColors.textSecondary,
          ),
        ),
        const SizedBox(height: CleverSpacing.space8),
        CleverGenderChips(
          selected: _selectedGender,
          onSelect: (value) => setState(() => _genderController.text = value),
        ),
      ],
    );
  }

  /// The stored value may be a legacy 'Male'/'Female' or a chip id.
  String? get _selectedGender {
    final lower = _genderController.text.trim().toLowerCase();
    if (lower == 'male' || lower == 'pria' || lower == 'laki-laki')
      return 'male';
    if (lower == 'female' || lower == 'wanita' || lower == 'perempuan') {
      return 'female';
    }
    if (lower == 'none') return 'none';
    return null;
  }
}

/// Read-only Clever field that opens the date picker.
class _BirthDateField extends StatelessWidget {
  const _BirthDateField({required this.controller, required this.onTap});

  final TextEditingController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasValue = controller.text.isNotEmpty;
    final value = hasValue ? controller.text : l10n.selectDate;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(CleverRadius.field),
      child: Container(
        height: CleverSizes.field,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: CleverColors.bgCanvas,
          borderRadius: BorderRadius.circular(CleverRadius.field),
          border: Border.all(
            color: CleverColors.surfaceInverse,
            width: CleverStrokes.hairline,
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cake_outlined,
              size: 22,
              color: CleverColors.surfaceInverse,
            ),
            const SizedBox(width: CleverSpacing.space12),
            Expanded(
              child: Text(
                value,
                style: CleverTypography.body.copyWith(
                  color: hasValue
                      ? CleverColors.textPrimary
                      : CleverColors.textSecondary.withValues(alpha: 0.55),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
