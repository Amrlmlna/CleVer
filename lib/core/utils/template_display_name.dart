import 'package:clever/l10n/generated/app_localizations.dart';

String templateDisplayName(String id, AppLocalizations l10n) {
  return switch (id.trim().toLowerCase()) {
    'ats' => l10n.atsHarvard,
    'creative' => l10n.creativeDesign,
    _ => id,
  };
}
