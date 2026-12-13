import 'package:collection/collection.dart';

import '../../../domain/entities/user_profile.dart';
import '../../profile/models/profile_section_data.dart';
import 'cv_bank_membership.dart';

/// Applies the user's explicit sheet edit to the latest Career Bank snapshot.
UserProfile applyCvReviewBankEdit({
  required UserProfile bank,
  required UserProfile bankAtOpen,
  required UserProfile before,
  required UserProfile after,
  required SectionType section,
}) {
  return switch (section) {
    SectionType.personalInfo => bank.copyWith(
      fullName:
          before.fullName != after.fullName && after.fullName.trim().isNotEmpty
          ? after.fullName
          : null,
      email: before.email != after.email && after.email.trim().isNotEmpty
          ? after.email
          : null,
      phoneNumber: before.phoneNumber != after.phoneNumber
          ? after.phoneNumber ?? ''
          : null,
      location: before.location != after.location ? after.location ?? '' : null,
      birthDate: before.birthDate != after.birthDate
          ? after.birthDate ?? ''
          : null,
      gender: before.gender != after.gender ? after.gender ?? '' : null,
    ),
    SectionType.experience => bank.copyWith(
      experience: _applyEntries(
        bank.experience,
        bankAtOpen.experience,
        before.experience,
        after.experience,
        (item) => item.id,
        CvBankMembership.sameExperience,
        (item) => item.toJson(),
        Experience.fromJson,
      ),
    ),
    SectionType.education => bank.copyWith(
      education: _applyEntries(
        bank.education,
        bankAtOpen.education,
        before.education,
        after.education,
        (item) => item.id,
        CvBankMembership.sameEducation,
        (item) => item.toJson(),
        Education.fromJson,
      ),
    ),
    SectionType.certifications => bank.copyWith(
      certifications: _applyEntries(
        bank.certifications,
        bankAtOpen.certifications,
        before.certifications,
        after.certifications,
        (item) => item.id,
        CvBankMembership.sameCertification,
        (item) => item.toJson(),
        Certification.fromJson,
      ),
    ),
    SectionType.skills => bank.copyWith(
      skills: [
        ...bank.skills,
        ...after.skills.where(
          (item) =>
              !CvBankMembership.containsSkill(before.skills, item) &&
              !CvBankMembership.containsSkill(bank.skills, item),
        ),
      ],
    ),
  };
}

int _findEntry<T>(
  List<T> entries,
  T item,
  String Function(T) id,
  bool Function(T, T) matches,
) {
  final exact = entries.indexWhere(
    (candidate) => id(item).isNotEmpty && id(candidate) == id(item),
  );
  if (exact >= 0) return exact;
  final possible = entries.asMap().entries.where(
    (row) => matches(row.value, item),
  );
  return possible.length == 1 ? possible.single.key : -1;
}

List<T> _applyEntries<T>(
  List<T> bank,
  List<T> bankAtOpen,
  List<T> before,
  List<T> after,
  String Function(T) id,
  bool Function(T, T) matches,
  Map<String, dynamic> Function(T) encode,
  T Function(Map<String, dynamic>) decode,
) {
  const equality = DeepCollectionEquality();
  final updated = [...bank];
  for (final item in after) {
    final draftIndex = _findEntry(before, item, id, matches);
    if (draftIndex >= 0 && before[draftIndex] == item) continue;

    final original = draftIndex >= 0 ? before[draftIndex] : item;
    final bankIndex = _findEntry(updated, original, id, matches);
    if (bankIndex < 0) {
      // Older drafts can contain unverified rows. Only new additions in
      // this sheet may create a Career Bank row from the draft.
      if (draftIndex < 0) updated.add(item);
      continue;
    }

    final bankAtOpenIndex = _findEntry(bankAtOpen, original, id, matches);
    final baseline = draftIndex >= 0
        ? original
        : bankAtOpenIndex >= 0
        ? bankAtOpen[bankAtOpenIndex]
        : updated[bankIndex];
    final beforeFields = encode(baseline);
    final newFields = encode(item);
    final changedFields = <String, dynamic>{
      for (final field in newFields.entries)
        if (field.key != 'id' &&
            field.key != 'fingerprint' &&
            !equality.equals(beforeFields[field.key], field.value))
          field.key: field.value,
    };
    if (changedFields.isNotEmpty) {
      updated[bankIndex] = decode({
        ...encode(updated[bankIndex]),
        ...changedFields,
      });
    }
  }
  return updated;
}
