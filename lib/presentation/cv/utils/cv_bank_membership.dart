import '../../../domain/entities/certification.dart';
import '../../../domain/entities/education.dart';
import '../../../domain/entities/experience.dart';
import '../../../domain/entities/skill.dart';
import '../../../core/utils/deduplication_utils.dart';

/// v1 "dipakai di cv vs dari career bank" counts for the review rows.
///
/// Membership semantics (approved for v1): every item currently in the CV
/// draft counts as used; bank items absent from the draft are the "dari
/// career bank" pool. Items match by id first — the tailor response keeps
/// the bank ids — then by a freshly computed identity fingerprint
/// (company/school + title/degree + start date, the profile merger's
/// identity anchor), then by lowercase name for skills, which have no id.
/// Per-item provenance badges arrive in v2 with backend origin flags.
abstract final class CvBankMembership {
  /// Per-item matchers for the picker ("is this bank entry already in the
  /// CV draft?") — same identity rules as the counts below.
  static bool containsExperience(List<Experience> list, Experience item) {
    return list.any((u) => _sameExperience(item, u));
  }

  static bool containsEducation(List<Education> list, Education item) {
    return list.any((u) => _sameEducation(item, u));
  }

  static bool containsCertification(
    List<Certification> list,
    Certification item,
  ) {
    return list.any((u) => _sameCertification(item, u));
  }

  static bool containsSkill(List<Skill> list, Skill item) {
    return list.any((u) => _sameSkill(item, u));
  }

  static int unusedBankExperiences(
    List<Experience> bank,
    List<Experience> used,
  ) {
    return bank.where((b) => !used.any((u) => _sameExperience(b, u))).length;
  }

  static int unusedBankEducation(List<Education> bank, List<Education> used) {
    return bank.where((b) => !used.any((u) => _sameEducation(b, u))).length;
  }

  static int unusedBankCertifications(
    List<Certification> bank,
    List<Certification> used,
  ) {
    return bank.where((b) => !used.any((u) => _sameCertification(b, u))).length;
  }

  static int unusedBankSkills(List<Skill> bank, List<Skill> used) {
    return bank.where((b) => !used.any((u) => _sameSkill(b, u))).length;
  }

  static bool _sameExperience(Experience a, Experience b) {
    if (a.id == b.id) return true;
    return _identity(a.companyName, a.jobTitle, a.startDate) ==
        _identity(b.companyName, b.jobTitle, b.startDate);
  }

  static bool _sameEducation(Education a, Education b) {
    if (a.id == b.id) return true;
    return _identity(a.schoolName, a.degree, a.startDate) ==
        _identity(b.schoolName, b.degree, b.startDate);
  }

  static bool _sameCertification(Certification a, Certification b) {
    if (a.id == b.id) return true;
    return _identity(a.issuer, a.name, a.date.year.toString()) ==
        _identity(b.issuer, b.name, b.date.year.toString());
  }

  static bool _sameSkill(Skill a, Skill b) {
    return a.name.trim().toLowerCase() == b.name.trim().toLowerCase();
  }

  static String _identity(String? org, String? title, String? startDate) {
    return DeduplicationUtils.generateFingerprint(
      companyOrSchool: org,
      titleOrDegree: title,
      startDate: startDate,
    );
  }
}
