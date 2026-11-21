import 'package:equatable/equatable.dart';
import 'user_profile.dart';
import 'tailor_analysis.dart';

class TailoredCVResult extends Equatable {
  final UserProfile profile;
  final String summary;
  final TailorAnalysis? analysis;

  /// True when the result was rebuilt from a saved draft — the analysis
  /// sheet must not auto-open on resume (approved decision); the card
  /// covers reopening.
  final bool fromDraft;

  const TailoredCVResult({
    required this.profile,
    required this.summary,
    this.analysis,
    this.fromDraft = false,
  });

  TailoredCVResult copyWith({
    UserProfile? profile,
    String? summary,
    TailorAnalysis? analysis,
    bool? fromDraft,
  }) {
    return TailoredCVResult(
      profile: profile ?? this.profile,
      summary: summary ?? this.summary,
      analysis: analysis ?? this.analysis,
      fromDraft: fromDraft ?? this.fromDraft,
    );
  }

  @override
  List<Object?> get props => [profile, summary, analysis, fromDraft];
}
