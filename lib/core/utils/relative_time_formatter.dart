import 'package:intl/intl.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

/// Normalizes raw timestamps into localized relative-time strings
/// ("1 hari lalu" / "3 days ago") for surfaces like Recent PDFs.
///
/// Intervals: < 1 min → just now, minutes, hours, days (1–6), weeks (1–3),
/// then an absolute date ("9 nov 2026"). One utility for the whole app —
/// do not re-derive this logic per card.
String formatRelativeTime(
  DateTime? timestamp,
  AppLocalizations l10n,
) {
  // Null / invalid / obviously-bogus timestamps fall back to "just now"
  // rather than fabricating a date.
  if (timestamp == null) return l10n.relTimeJustNow;

  final now = DateTime.now();
  // Future timestamps (clock skew, sync races) read as "just now".
  if (timestamp.isAfter(now)) return l10n.relTimeJustNow;

  final diff = now.difference(timestamp);

  if (diff.inMinutes < 1) return l10n.relTimeJustNow;
  if (diff.inMinutes < 60) return l10n.relTimeMinutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l10n.relTimeHoursAgo(diff.inHours);
  if (diff.inDays < 7) return l10n.relTimeDaysAgo(diff.inDays);
  if (diff.inDays < 28) return l10n.relTimeWeeksAgo(diff.inDays ~/ 7);

  return DateFormat('d MMM y', Intl.getCurrentLocale()).format(timestamp);
}
