/// Premium products sold in the stores (task 1.14).
enum PremiumPeriod { monthly, yearly }

abstract final class PremiumProducts {
  // TODO(erick): create these subscriptions with exactly these ids in Play
  // Console and App Store Connect (prices are set there, not in the app).
  static const String monthly = 'examen_premium_mensual';
  static const String yearly = 'examen_premium_anual';

  static const Set<String> ids = {monthly, yearly};

  static PremiumPeriod? periodOf(String productId) => switch (productId) {
    monthly => PremiumPeriod.monthly,
    yearly => PremiumPeriod.yearly,
    _ => null,
  };

  static String idOf(PremiumPeriod p) =>
      p == PremiumPeriod.monthly ? monthly : yearly;
}

/// Last time the store said this subscription was active.
class SubscriptionRecord {
  const SubscriptionRecord({required this.productId, required this.verifiedAt});

  final String productId;
  final DateTime verifiedAt;
}

/// When premium counts as active. The store confirms the subscription on
/// every launch with internet (and on each renewal); without internet the
/// last confirmation is trusted for one billing period plus [grace].
// TODO(fase-1): validate purchases on the backend too (task 1.11/1.14).
abstract final class SubscriptionRules {
  static const Duration grace = Duration(days: 7);

  static Duration periodLength(PremiumPeriod p) => p == PremiumPeriod.monthly
      ? const Duration(days: 31)
      : const Duration(days: 366);

  /// Until when [record] keeps premium on (null = not premium).
  static DateTime? activeUntil(SubscriptionRecord? record) {
    if (record == null) return null;
    final period = PremiumProducts.periodOf(record.productId);
    if (period == null) return null;
    return record.verifiedAt.add(periodLength(period) + grace);
  }

  static bool isActive(SubscriptionRecord? record, DateTime now) {
    final until = activeUntil(record);
    return until != null && now.isBefore(until);
  }
}
