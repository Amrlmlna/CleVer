typedef GrowthSink = void Function(String event, Map<String, Object> fields);

/// One repository invocation, including any silent-to-interactive fallback.
class AuthAttempt {
  AuthAttempt(this._emit, this.id, this.method) {
    if (method == 'google') stage = 'initialize';
    _emit('auth_attempted', _fields);
  }

  final GrowthSink _emit;
  final String id;
  final String method;
  final _clock = Stopwatch()..start();
  String stage = 'firebase';
  bool _finished = false;

  Map<String, Object> get _fields => {
    'auth_attempt_id': id,
    'method': method,
    'stage': stage,
    'elapsed_ms': _clock.elapsedMilliseconds,
  };

  void enter(String next) {
    stage = next;
    _emit('auth_stage_started', _fields);
  }

  void succeed({required bool isNewAccount}) {
    if (_finished) return;
    _finished = true;
    _emit('auth_succeeded', {
      ..._fields,
      'account_status': isNewAccount ? 'new' : 'returning',
      'outcome': 'success',
    });
  }

  void fail(String reason) {
    if (_finished) return;
    _finished = true;
    // Keep the existing failure series comparable across releases.
    _emit('auth_failed', {
      ..._fields,
      'reason': reason,
      'outcome': reason == 'canceled' ? 'cancelled' : 'error',
    });
  }

  void setupFailed(String reason) {
    _emit('signup_setup_failed', {..._fields, 'reason': reason});
  }
}

/// Only count accounts previously observed unverified on this installation.
/// Serialize reload and userChanges observations so they cannot double emit.
class VerificationTracker {
  VerificationTracker(this._emit, this._read, this._write);

  final GrowthSink _emit;
  final Future<bool> Function(String key) _read;
  final Future<void> Function(String key, bool pending) _write;
  Future<void> _queue = Future.value();

  Future<void> observe(String uid, bool verified, bool Function() isCurrent) {
    _queue = _queue
        .then((_) async {
          final key = 'pending_email_verification_v1_$uid';
          final pending = await _read(key);
          if (!verified) {
            if (!pending) await _write(key, true);
          } else if (pending && isCurrent()) {
            await _write(key, false);
            if (isCurrent()) {
              _emit('signup_email_verified', {'method': 'password'});
            }
          }
        })
        .catchError((Object _) {
          // Local analytics storage must never break the authentication stream.
        });
    return _queue;
  }
}
