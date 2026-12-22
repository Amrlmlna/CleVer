import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../templates/providers/template_provider.dart';

/// Shared Pro / Job Hunter Pass entitlement flag derived from [templatesProvider].
final isSubscribedProvider = Provider<bool>((ref) {
  final templates = ref.watch(templatesProvider).valueOrNull;
  if (templates == null) return false;
  return templates.any((t) => t.isSubscribed);
});
