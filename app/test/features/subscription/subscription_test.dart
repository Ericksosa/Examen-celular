import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:examen_app/core/database/app_database.dart';
import 'package:examen_app/core/preferences/preferences_repository.dart';
import 'package:examen_app/features/subscription/data/purchase_service.dart';
import 'package:examen_app/features/subscription/domain/entitlements.dart';
import 'package:examen_app/features/subscription/domain/subscription.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// A store that answers like Google Play, without the network.
class _FakeStore implements StoreGateway {
  bool available = true;

  /// What the teacher's store account has active.
  final Set<String> active = {};
  final _stream = StreamController<List<StorePurchase>>.broadcast();
  int completed = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<List<StoreProduct>> products(Set<String> ids) async => [
    const StoreProduct(id: PremiumProducts.monthly, price: r'US$2.99'),
    const StoreProduct(id: PremiumProducts.yearly, price: r'US$24.99'),
  ];

  @override
  Future<void> buy(String productId) async {
    active.add(productId);
    _stream.add([
      StorePurchase(
        productId: productId,
        status: StorePurchaseStatus.purchased,
        complete: () async => completed++,
      ),
    ]);
  }

  @override
  Future<void> restore() async {
    _stream.add([
      for (final id in active)
        StorePurchase(productId: id, status: StorePurchaseStatus.restored),
    ]);
  }

  @override
  Stream<List<StorePurchase>> get purchases => _stream.stream;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('SubscriptionRules', () {
    final t0 = DateTime.utc(2026, 1, 1);
    SubscriptionRecord rec(String id) =>
        SubscriptionRecord(productId: id, verifiedAt: t0);

    test('monthly: period plus 7 days of grace without internet', () {
      final r = rec(PremiumProducts.monthly);
      expect(
        SubscriptionRules.isActive(r, t0.add(const Duration(days: 37))),
        isTrue,
      );
      expect(
        SubscriptionRules.isActive(r, t0.add(const Duration(days: 38))),
        isFalse,
      );
    });

    test('yearly lasts the year; unknown product or none is free', () {
      expect(
        SubscriptionRules.isActive(
          rec(PremiumProducts.yearly),
          t0.add(const Duration(days: 370)),
        ),
        isTrue,
      );
      expect(SubscriptionRules.isActive(rec('other'), t0), isFalse);
      expect(SubscriptionRules.isActive(null, t0), isFalse);
    });
  });

  group('PurchaseService', () {
    late AppDatabase db;
    late PreferencesRepository prefs;
    late _FakeStore store;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      prefs = PreferencesRepository(db);
      store = _FakeStore();
    });
    tearDown(() => db.close());

    Future<Entitlements> entitlements() async {
      final c = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(c.dispose);
      c.listen(preferencesProvider, (_, _) {});
      await c.read(preferencesProvider.future);
      return c.read(entitlementsProvider);
    }

    test('buying turns premium on and completes the purchase', () async {
      final s = PurchaseService(prefs, store);
      await s.start();
      expect(s.products.value[PremiumPeriod.yearly]?.price, r'US$24.99');
      expect((await entitlements()).isPremium, isFalse);

      await s.buy(PremiumPeriod.monthly);
      await pumpEventQueue();
      expect(s.state.value, PurchaseState.success);
      expect(store.completed, 1);
      expect((await entitlements()).isPremium, isTrue);
      s.dispose();
    });

    test('restore on a new phone brings premium back', () async {
      store.active.add(PremiumProducts.yearly);
      final s = PurchaseService(prefs, store);
      await s.start();
      unawaited(s.restore());
      await pumpEventQueue();
      expect((await entitlements()).isPremium, isTrue);
      s.dispose();
    });

    test('cancelled in the store: premium ends at the next launch', () async {
      await prefs.setAll({
        Preferences.kPremiumProduct: PremiumProducts.monthly,
        Preferences.kPremiumVerifiedAt: DateTime.now().toIso8601String(),
      });
      expect((await entitlements()).isPremium, isTrue);
      final s = PurchaseService(prefs, store);
      await s.start();
      await s.refresh(settle: Duration.zero);
      expect((await entitlements()).isPremium, isFalse);
      s.dispose();
    });

    test('no store (PC, web): unavailable, nothing changes', () async {
      store.available = false;
      final s = PurchaseService(prefs, store);
      await s.start();
      expect(s.state.value, PurchaseState.unavailable);
      s.dispose();
    });
  });
}
