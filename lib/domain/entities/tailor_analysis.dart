import 'package:equatable/equatable.dart';
import '../../core/utils/format_utils.dart';

class RequirementCheck extends Equatable {
  final String field;
  final bool isMet;
  final String message;

  const RequirementCheck({
    required this.field,
    required this.isMet,
    required this.message,
  });

  factory RequirementCheck.fromJson(Map<String, dynamic> json) {
    return RequirementCheck(
      field: FormatUtils.ensureString(json['field'], fallback: 'Requirement'),
      isMet: json['isMet'] as bool? ?? false,
      message: FormatUtils.ensureString(json['message']),
    );
  }

  Map<String, dynamic> toJson() {
    return {'field': field, 'isMet': isMet, 'message': message};
  }

  @override
  List<Object?> get props => [field, isMet, message];
}

class TailorAnalysis extends Equatable {
  final String naturalResponse;
  final List<RequirementCheck> requirementChecks;
  final List<({String field, String message})>? unassessedRequirements;

  const TailorAnalysis({
    required this.naturalResponse,
    this.requirementChecks = const [],
    this.unassessedRequirements,
  });

  int get assessedCount => requirementChecks.length;
  int get metCount => requirementChecks.where((check) => check.isMet).length;
  bool get hasAssessmentScope => unassessedRequirements != null;

  factory TailorAnalysis.fromJson(Map<String, dynamic> json) {
    final checks = json['requirementChecks'];
    final unassessed = json['unassessedRequirements'];
    return TailorAnalysis(
      naturalResponse: FormatUtils.ensureString(json['naturalResponse']),
      requirementChecks: checks is List
          ? checks
                .whereType<Map<String, dynamic>>()
                .where((check) => check['isMet'] is bool)
                .map(RequirementCheck.fromJson)
                .toList()
          : const [],
      unassessedRequirements: unassessed is List
          ? unassessed
                .whereType<Map>()
                .map(
                  (entry) => (
                    field: FormatUtils.ensureString(entry['field']),
                    message: FormatUtils.ensureString(entry['message']),
                  ),
                )
                .where((entry) => entry.message.isNotEmpty)
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'naturalResponse': naturalResponse,
      'requirementChecks': requirementChecks.map((e) => e.toJson()).toList(),
      if (unassessedRequirements case final entries?)
        'unassessedRequirements': [
          for (final entry in entries)
            {'field': entry.field, 'message': entry.message},
        ],
    };
  }

  @override
  List<Object?> get props => [
    naturalResponse,
    requirementChecks,
    unassessedRequirements,
  ];
}
