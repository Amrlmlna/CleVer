// Run directly with Dart. No Firebase, Flutter engine or network required.
import 'package:clever/core/services/auth_analytics.dart';
import 'package:clever/presentation/profile/providers/cv_import_status.dart';

void check(bool condition, String message) {
  if (!condition) throw StateError(message);
}

Future<void> main() async {
  final events = <(String, Map<String, Object>)>[];
  void record(String name, Map<String, Object> fields) =>
      events.add((name, fields));

  AuthAttempt(record, 'one', 'google')
    ..enter('interactive')
    ..fail('canceled')
    ..fail('unexpected');
  check(events.length == 3, 'duplicate failure');
  check(events.every((e) => e.$2['auth_attempt_id'] == 'one'), 'attempt ID');
  check(events.last.$2['outcome'] == 'cancelled', 'user cancellation');
  check(events.last.$2['stage'] == 'interactive', 'provider stage');
  AuthAttempt(record, 'two', 'google')
    ..succeed(isNewAccount: false)
    ..fail('unexpected');
  check(
    events.last.$1 == 'auth_succeeded' &&
        events.last.$2['auth_attempt_id'] == 'two',
    'retry result',
  );
  AuthAttempt(record, 'three', 'email_signup')
    ..succeed(isNewAccount: true)
    ..stage = 'send_verification'
    ..setupFailed('network-request-failed');
  check(events.last.$1 == 'signup_setup_failed', 'post-auth setup');
  check(events.where((e) => e.$1 == 'auth_failed').length == 1, 'terminals');

  events.clear();
  final pending = <String>{};
  VerificationTracker tracker() => VerificationTracker(
    record,
    (key) async => pending.contains(key),
    (key, value) async {
      if (value) {
        pending.add(key);
      } else {
        pending.remove(key);
      }
    },
  );
  await tracker().observe('existing', true, () => true);
  await tracker().observe('accountA', false, () => true);
  final resumed = tracker();
  await resumed.observe('accountB', true, () => true);
  await resumed.observe('accountA', true, () => false);
  check(events.isEmpty, 'verified returning account or stale callback');
  await Future.wait([
    resumed.observe('accountA', true, () => true),
    resumed.observe('accountA', true, () => true),
  ]);
  check(events.single.$1 == 'signup_email_verified', 'verification once');
  check(!events.toString().contains('accountA'), 'local key leaked');

  for (final (status, readError, profile, expected) in [
    (CVImportStatus.cancelled, false, false, 'cancelled'),
    (CVImportStatus.cancelled, true, false, 'read_error'),
    (CVImportStatus.noText, false, false, 'no_text'),
    (CVImportStatus.noText, true, false, 'read_error'),
    (CVImportStatus.error, false, false, 'parse_error'),
    (CVImportStatus.success, false, false, 'error'),
    (CVImportStatus.success, true, true, 'success'),
    (CVImportStatus.success, false, true, 'success'),
  ]) {
    check(
      status.analyticsOutcome(readError: readError, hasProfile: profile) ==
          expected,
      expected,
    );
  }
  print('Authentication, verification and import checks passed.');
}
