import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/cv_template.dart';
import '../../../domain/repositories/template_repository.dart';
import '../../../data/repositories/template_repository_impl.dart';
import '../../../data/datasources/remote_template_datasource.dart';
import '../../auth/providers/auth_state_provider.dart';

final remoteTemplateDataSourceProvider = Provider<RemoteTemplateDataSource>((
  ref,
) {
  return RemoteTemplateDataSource();
});

final templateRepositoryProvider = Provider<TemplateRepository>((ref) {
  final dataSource = ref.watch(remoteTemplateDataSourceProvider);
  return TemplateRepositoryImpl(remoteDataSource: dataSource);
});

final templatesProvider = FutureProvider<List<CVTemplate>>((ref) async {
  // Watch auth state to ensure templates refresh when user login/logout
  ref.watch(authStateProvider);

  final repository = ref.watch(templateRepositoryProvider);
  return repository.getAllTemplates();
});

/// Refreshes [templatesProvider] after a purchase completes, retrying briefly
/// so backend webhook / entitlement sync can catch up.
Future<List<CVTemplate>> refreshTemplatesAfterPurchase({
  required VoidCallback invalidate,
  required Future<List<CVTemplate>> Function() readFuture,
  List<Duration> retryDelays = const [
    Duration(milliseconds: 400),
    Duration(milliseconds: 800),
    Duration(milliseconds: 1200),
  ],
}) async {
  Future<List<CVTemplate>> fetchOnce() async {
    try {
      invalidate();
      return await readFuture();
    } catch (_) {
      return const <CVTemplate>[];
    }
  }

  var templates = await fetchOnce();
  for (final delay in retryDelays) {
    if (templates.any((t) => t.isSubscribed)) return templates;
    await Future<void>.delayed(delay);
    templates = await fetchOnce();
  }
  return templates;
}
