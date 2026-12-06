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
  final String? company;
  final String jobDescription;
  final String? contentLocale;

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
    this.company,
    this.jobDescription = '',
    this.contentLocale,
    this.analysis,
  });

  CVData copyWith({
    String? id,
    UserProfile? userProfile,
    String? summary,
    String? styleId,
    DateTime? createdAt,
    String? jobTitle,
    String? company,
    String? jobDescription,
    String? contentLocale,
    TailorAnalysis? analysis,
  }) {
    return CVData(
      id: id ?? this.id,
      userProfile: userProfile ?? this.userProfile,
      summary: summary ?? this.summary,
      styleId: styleId ?? this.styleId,
      createdAt: createdAt ?? this.createdAt,
      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      jobDescription: jobDescription ?? this.jobDescription,
      contentLocale: contentLocale ?? this.contentLocale,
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
      'company': company,
      'jobDescription': jobDescription,
      'contentLocale': contentLocale,
      'analysis': analysis?.toJson(),
    };
  }

  static DateTime _parseDateTime(dynamic raw) {
    if (raw is String) {
      return DateTime.tryParse(raw) ?? DateTime.now();
    }
    if (raw is Map) {
      final secs = raw['_seconds'] ?? raw['seconds'];
      if (secs is num) {
        return DateTime.fromMillisecondsSinceEpoch((secs * 1000).round());
      }
    }
    return DateTime.now();
  }

  factory CVData.fromJson(Map<String, dynamic> json) {
    final rawProfile = json['userProfile'];
    if (rawProfile is! Map) {
      throw const FormatException('Missing userProfile');
    }

    return CVData(
      id: json['id']?.toString() ?? '',
      userProfile: UserProfile.fromJson(Map<String, dynamic>.from(rawProfile)),
      summary:
          (json['summary'] ?? json['generatedSummary'])?.toString() ??
          'Summary not available',
      styleId: json['styleId']?.toString() ?? 'ats',
      createdAt: _parseDateTime(json['createdAt']),
      jobTitle: json['jobTitle']?.toString() ?? 'Untitled Job',
      company: json['company']?.toString(),
      jobDescription: json['jobDescription']?.toString() ?? '',
      contentLocale: json['contentLocale']?.toString(),
      analysis: json['analysis'] is Map
          ? TailorAnalysis.fromJson(
              Map<String, dynamic>.from(json['analysis'] as Map),
            )
          : null,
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
    company,
    jobDescription,
    contentLocale,
    analysis,
  ];
}
