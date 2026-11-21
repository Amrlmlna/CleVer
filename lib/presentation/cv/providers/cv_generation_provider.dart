import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/datasources/remote_cv_datasource.dart';
import '../../../domain/entities/user_profile.dart';
import '../../../domain/repositories/cv_repository.dart';
import '../../../data/repositories/cv_repository_impl.dart';
import '../../../domain/entities/job_input.dart';
import '../../../domain/entities/tailor_analysis.dart';
import '../../../domain/entities/tailoring_options.dart';

final remoteCVDataSourceProvider = Provider<RemoteCVDataSource>((ref) {
  return RemoteCVDataSource();
});

final cvRepositoryProvider = Provider<CVRepository>((ref) {
  final dataSource = ref.watch(remoteCVDataSourceProvider);
  return CVRepositoryImpl(remoteDataSource: dataSource);
});

class CVCreationState {
  final JobInput? jobInput;
  final UserProfile? userProfile;
  final String? summary;
  final TailorAnalysis? analysis;
  final String selectedStyle;
  final String? currentDraftId;
  final TailoringOptions tailoringOptions;
  final String? contentLocale;

  const CVCreationState({
    this.jobInput,
    this.userProfile,
    this.summary,
    this.analysis,
    this.selectedStyle = 'ATS',
    this.currentDraftId,
    this.tailoringOptions = const TailoringOptions(),
    this.contentLocale,
  });

  CVCreationState copyWith({
    JobInput? jobInput,
    UserProfile? userProfile,
    String? summary,
    TailorAnalysis? analysis,
    String? selectedStyle,
    String? currentDraftId,
    TailoringOptions? tailoringOptions,
    String? contentLocale,
  }) {
    return CVCreationState(
      jobInput: jobInput ?? this.jobInput,
      userProfile: userProfile ?? this.userProfile,
      summary: summary ?? this.summary,
      analysis: analysis ?? this.analysis,
      selectedStyle: selectedStyle ?? this.selectedStyle,
      currentDraftId: currentDraftId ?? this.currentDraftId,
      tailoringOptions: tailoringOptions ?? this.tailoringOptions,
      contentLocale: contentLocale ?? this.contentLocale,
    );
  }
}

class CVCreationNotifier extends Notifier<CVCreationState> {
  @override
  CVCreationState build() {
    return const CVCreationState();
  }

  void setJobInput(JobInput input) {
    state = state.copyWith(jobInput: input);
  }

  void setUserProfile(UserProfile profile) {
    state = state.copyWith(userProfile: profile);
  }

  void setSummary(String summary) {
    state = state.copyWith(summary: summary);
  }

  void setAnalysis(TailorAnalysis? analysis) {
    state = state.copyWith(analysis: analysis);
  }

  void setStyle(String style) {
    state = state.copyWith(selectedStyle: style);
  }

  void setCurrentDraftId(String id) {
    state = state.copyWith(currentDraftId: id);
  }

  void setTailoringOptions(TailoringOptions options) {
    state = state.copyWith(tailoringOptions: options);
  }

  void setContentLocale(String locale) {
    state = state.copyWith(contentLocale: locale);
  }
}

final cvCreationProvider =
    NotifierProvider<CVCreationNotifier, CVCreationState>(
      CVCreationNotifier.new,
    );
