import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/datasources/remote_cv_datasource.dart';
import '../../../data/datasources/remote_library_datasource.dart';
import '../../../domain/entities/job_application.dart';
import '../../auth/providers/auth_state_provider.dart';

class ApplicationLibrary {
  const ApplicationLibrary(this.applications, this.notifications);

  final List<JobApplication> applications;
  final List<ApplicationNotification> notifications;

  List<JobApplication> forPdf(String id) =>
      applications.where((app) => app.pdfIds.contains(id)).toList();
}

final applicationLibraryProvider =
    AsyncNotifierProvider<ApplicationLibraryNotifier, ApplicationLibrary>(
      ApplicationLibraryNotifier.new,
    );

class ApplicationLibraryNotifier extends AsyncNotifier<ApplicationLibrary> {
  final _api = RemoteLibraryDataSource();
  int _refreshVersion = 0;
  bool _active = false;

  String? get _uid => ref.read(authStateProvider).value?.uid;

  @override
  Future<ApplicationLibrary> build() async {
    final uid = ref.watch(
      authStateProvider.select((state) => state.value?.uid),
    );
    _active = true;
    ref.onDispose(() => _active = false);
    _refreshVersion++;
    return uid == null ? const ApplicationLibrary([], []) : _load();
  }

  Future<ApplicationLibrary> _load() async {
    final json = await _api.listApplications();
    return ApplicationLibrary(
      (json['applications'] as List)
          .map((row) => JobApplication.fromJson(row as Map<String, dynamic>))
          .toList(),
      (json['notifications'] as List)
          .map(
            (row) =>
                ApplicationNotification.fromJson(row as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Future<void> refresh() async {
    final uid = _uid;
    if (uid == null) return;
    final version = ++_refreshVersion;
    final next = await AsyncValue.guard(_load);
    if (_active && uid == _uid && version == _refreshVersion) state = next;
  }

  Future<void> _mutate(Future<void> Function() write) async {
    final uid = _uid;
    if (uid == null) throw ApiException(401);
    try {
      await write();
    } on ApiException catch (error) {
      if (error.statusCode == 409 && _active && _uid == uid) await refresh();
      rethrow;
    }
    if (_active && _uid == uid) await refresh();
  }

  Future<void> create(String id, String pdfId, String date, String posting) =>
      _mutate(
        () => _api.saveApplication(id, {
          'pdfId': pdfId,
          'submittedOn': date,
          'posting': posting,
        }, create: true),
      );

  Future<void> updateApplication(
    JobApplication app,
    Map<String, dynamic> data,
  ) => _mutate(
    () => _api.saveApplication(app.id, {'revision': app.revision, ...data}),
  );

  Future<void> remove(JobApplication app) =>
      _mutate(() => _api.deleteApplication(app.id, app.revision));

  Future<void> markRead(String id) =>
      _mutate(() => _api.readApplicationNotification(id));

  Future<void> markAllRead() => _mutate(_api.readAllApplicationNotifications);
}
