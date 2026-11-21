import 'package:equatable/equatable.dart';
import 'tailor_analysis.dart';
import 'user_profile.dart';

class CVData extends Equatable {
  final String id;
  final UserProfile userProfile;
  final String summary;
  final String styleId;
  final DateTime createdAt;
  final String jobTitle;
  final String jobDescription;

  /// The tailor analysis rides with the draft (autosaved at tailoring
  /// success) so a resumed review restores the plum card; legacy drafts
  /// have none and simply show no card.
  final TailorAnalysis? analysis;

  const CVData({
    required this.id,
    required this.userProfile,
    required this.summary,
    required this.styleId,
    required this.createdAt,
    required this.jobTitle,
    this.jobDescription = '',
    this.analysis,
  });

  CVData copyWith({
    String? id,
    UserProfile? userProfile,
    String? summary,
    String? styleId,
    DateTime? createdAt,
    String? jobTitle,
    String? jobDescription,
    TailorAnalysis? analysis,
  }) {
    return CVData(
      id: id ?? this.id,
      userProfile: userProfile ?? this.userProfile,
      summary: summary ?? this.summary,
      styleId: styleId ?? this.styleId,
      createdAt: createdAt ?? this.createdAt,
      jobTitle: jobTitle ?? this.jobTitle,
      jobDescription: jobDescription ?? this.jobDescription,
      analysis: analysis ?? this.analysis,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userProfile': userProfile.toJson(),
      'summary': summary,
      'styleId': styleId,
      'createdAt': createdAt.toIso8601String(),
      'jobTitle': jobTitle,
      'jobDescription': jobDescription,
      'analysis': analysis?.toJson(),
    };
  }

  factory CVData.fromJson(Map<String, dynamic> json) {
    return CVData(
      id: json['id'] as String,
      userProfile: UserProfile.fromJson(
        json['userProfile'] as Map<String, dynamic>,
      ),
      summary:
          (json['summary'] ?? json['generatedSummary']) as String? ??
          'Summary not available',
      styleId: json['styleId'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      jobTitle: json['jobTitle'] as String? ?? 'Untitled Job',
      jobDescription: json['jobDescription'] as String? ?? '',
      analysis: json['analysis'] == null
          ? null
          : TailorAnalysis.fromJson(json['analysis'] as Map<String, dynamic>),
    );
  }

  @override
  List<Object?> get props => [
    id,
    userProfile,
    summary,
    styleId,
    createdAt,
    jobTitle,
    jobDescription,
    analysis,
  ];
}
