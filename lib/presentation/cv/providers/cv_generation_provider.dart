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

const Object _unset = Object();

class CVCreationState {
  final JobInput? jobInput;
  final UserProfile? userProfile;
  final String? summary;
  final TailorAnalysis? analysis;
  final String selectedStyle;
  final String? currentDraftId;
  final TailoringOptions tailoringOptions;
  final String? contentLocale;
  final String? exportReturnPath;

  const CVCreationState({
    this.jobInput,
    this.userProfile,
    this.summary,
    this.analysis,
    this.selectedStyle = 'ats',
    this.currentDraftId,
    this.tailoringOptions = const TailoringOptions(),
    this.contentLocale,
    this.exportReturnPath,
  });

  CVCreationState copyWith({
    JobInput? jobInput,
    Object? userProfile = _unset,
    Object? summary = _unset,
    Object? analysis = _unset,
    String? selectedStyle,
    Object? currentDraftId = _unset,
    TailoringOptions? tailoringOptions,
    Object? contentLocale = _unset,
    Object? exportReturnPath = _unset,
  }) {
    return CVCreationState(
      jobInput: jobInput ?? this.jobInput,
      userProfile: identical(userProfile, _unset)
          ? this.userProfile
          : userProfile as UserProfile?,
      summary: identical(summary, _unset) ? this.summary : summary as String?,
      analysis: identical(analysis, _unset)
          ? this.analysis
          : analysis as TailorAnalysis?,
      selectedStyle: selectedStyle ?? this.selectedStyle,
      currentDraftId: identical(currentDraftId, _unset)
          ? this.currentDraftId
          : currentDraftId as String?,
      tailoringOptions: tailoringOptions ?? this.tailoringOptions,
      contentLocale: identical(contentLocale, _unset)
          ? this.contentLocale
          : contentLocale as String?,
      exportReturnPath: identical(exportReturnPath, _unset)
          ? this.exportReturnPath
          : exportReturnPath as String?,
    );
  }
}

class CVCreationNotifier extends Notifier<CVCreationState> {
  @override
  CVCreationState build() {
    return const CVCreationState();
  }

  void startNewCV(JobInput input) {
    state = CVCreationState(
      jobInput: input,
      selectedStyle: state.selectedStyle,
      tailoringOptions: state.tailoringOptions,
    );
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

  void setCurrentDraftId(String? id) {
    state = state.copyWith(currentDraftId: id);
  }

  void setExportReturnPath(String path) {
    state = state.copyWith(exportReturnPath: path);
  }

  void setTailoringOptions(TailoringOptions options) {
    state = state.copyWith(tailoringOptions: options);
  }

  void setContentLocale(String? locale) {
    state = state.copyWith(contentLocale: locale);
  }
}

final cvCreationProvider =
    NotifierProvider<CVCreationNotifier, CVCreationState>(
      CVCreationNotifier.new,
    );
