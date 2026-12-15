enum PromoSpinEligibility { available, active, expired, redeemed, ineligible }

/// Server-backed one-time spin promo state with local clock-offset compensation
/// so the 24-hour countdown remains accurate even when the device clock is skewed.
class PromoSpinState {
  final PromoSpinEligibility eligibility;
  final String? spinId;
  final String? offeringId;
  final int? discountBadgePercent;
  final DateTime? spunAt;
  final DateTime? expiresAt;
  final Duration clockOffset;

  const PromoSpinState({
    required this.eligibility,
    this.spinId,
    this.offeringId,
    this.discountBadgePercent,
    this.spunAt,
    this.expiresAt,
    this.clockOffset = Duration.zero,
  });

  const PromoSpinState.ineligible()
    : eligibility = PromoSpinEligibility.ineligible,
      spinId = null,
      offeringId = null,
      discountBadgePercent = null,
      spunAt = null,
      expiresAt = null,
      clockOffset = Duration.zero;

  factory PromoSpinState.fromJson(
    Map<String, dynamic> json, {
    DateTime? localNow,
  }) {
    final eligibility = switch (json['state'] as String?) {
      'available' => PromoSpinEligibility.available,
      'active' => PromoSpinEligibility.active,
      'expired' => PromoSpinEligibility.expired,
      'redeemed' => PromoSpinEligibility.redeemed,
      _ => PromoSpinEligibility.ineligible,
    };

    final now = localNow ?? DateTime.now();
    final serverNowRaw = json['serverNow'] as String?;
    final serverNow = serverNowRaw != null
        ? DateTime.tryParse(serverNowRaw)
        : null;
    final clockOffset = serverNow != null
        ? serverNow.difference(now)
        : Duration.zero;

    final spunAtRaw = json['spunAt'] as String?;
    final expiresAtRaw = json['expiresAt'] as String?;

    return PromoSpinState(
      eligibility: eligibility,
      spinId: switch (json['spinId']) {
        String id => id,
        _ => null,
      },
      offeringId: json['offeringId'] as String?,
      discountBadgePercent: (json['discountBadgePercent'] as num?)?.toInt(),
      spunAt: spunAtRaw != null ? DateTime.tryParse(spunAtRaw) : null,
      expiresAt: expiresAtRaw != null ? DateTime.tryParse(expiresAtRaw) : null,
      clockOffset: clockOffset,
    );
  }

  DateTime effectiveNow([DateTime? localNow]) =>
      (localNow ?? DateTime.now()).add(clockOffset);

  Duration get remainingDuration {
    final expiry = expiresAt;
    if (expiry == null) return Duration.zero;
    final diff = expiry.difference(effectiveNow());
    return diff.isNegative ? Duration.zero : diff;
  }

  bool get isActive =>
      eligibility == PromoSpinEligibility.active &&
      offeringId != null &&
      remainingDuration > Duration.zero;

  Map<String, Object> get analyticsFields => {
    'spin_state': eligibility.name,
    if (spinId != null) 'spin_id': spinId!,
    if (offeringId != null) 'promo_offering_id': offeringId!,
    if (discountBadgePercent != null)
      'discount_badge_percent': discountBadgePercent!,
    if (expiresAt != null) 'remaining_seconds': remainingDuration.inSeconds,
    if (spunAt != null)
      'elapsed_since_spin_seconds': effectiveNow()
          .difference(spunAt!)
          .inSeconds,
  };

  bool get canSpin => eligibility == PromoSpinEligibility.available;

  int get displayDiscountPercent =>
      discountBadgePercent ?? (offeringId == 'promo_max' ? 62 : 34);

  PromoSpinState markRedeemed() => PromoSpinState(
    eligibility: PromoSpinEligibility.redeemed,
    spinId: spinId,
    offeringId: offeringId,
    discountBadgePercent: discountBadgePercent,
    spunAt: spunAt,
    expiresAt: expiresAt,
    clockOffset: clockOffset,
  );

  PromoSpinState markExpired() => PromoSpinState(
    eligibility: PromoSpinEligibility.expired,
    spinId: spinId,
    offeringId: offeringId,
    discountBadgePercent: discountBadgePercent,
    spunAt: spunAt,
    expiresAt: expiresAt,
    clockOffset: clockOffset,
  );
}
