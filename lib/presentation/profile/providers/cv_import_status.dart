enum CVImportStatus {
  idle,
  processing,
  success,
  cancelled,
  noText,
  error;

  String analyticsOutcome({
    required bool readError,
    required bool hasProfile,
  }) => switch (this) {
    success when hasProfile => 'success',
    cancelled || noText when readError => 'read_error',
    cancelled => 'cancelled',
    noText => 'no_text',
    error => 'parse_error',
    _ => 'error',
  };
}
