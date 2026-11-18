import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../core/preferences/preferences_repository.dart';
import '../domain/subscription.dart';

/// A product as the store sells it (price already localized by the store).
class StoreProduct {
  const StoreProduct({required this.id, required this.price});

  final String id;
  final String price;
}

enum StorePurchaseStatus { pending, purchased, restored, error, canceled }

class StorePurchase {
  const StorePurchase({
    required this.productId,
    required this.status,
    this.error,
    this.complete,
  });

  final String productId;
  final StorePurchaseStatus status;
  final String? error;

  /// Must be called once a purchase is delivered (null if not needed).
  final Future<void> Function()? complete;
}

/// The store, behind an interface so the rules can be tested without it.
abstract class StoreGateway {
  Future<bool> isAvailable();
  Future<List<StoreProduct>> products(Set<String> ids);
  Future<void> buy(String productId);
  Future<void> restore();
  Stream<List<StorePurchase>> get purchases;
}

/// Google Play / App Store through `in_app_purchase`.
class InAppPurchaseGateway implements StoreGateway {
  InAppPurchaseGateway([InAppPurchase? iap])
    : _iap = iap ?? InAppPurchase.instance;

  final InAppPurchase _iap;
  final Map<String, ProductDetails> _details = {};

  @override
  Future<bool> isAvailable() async {
    // Windows, macOS desktop builds and web have no store here.
    if (kIsWeb ||
        !{
          TargetPlatform.android,
          TargetPlatform.iOS,
        }.contains(defaultTargetPlatform)) {
      return false;
    }
    try {
      return await _iap.isAvailable();
    } on Object {
      return false;
    }
  }

  @override
  Future<List<StoreProduct>> products(Set<String> ids) async {
    final r = await _iap.queryProductDetails(ids);
    for (final d in r.productDetails) {
      _details[d.id] = d;
    }
    return [
      for (final d in r.productDetails) StoreProduct(id: d.id, price: d.price),
    ];
  }

  @override
  Future<void> buy(String productId) async {
    final d = _details[productId];
    if (d == null) throw StateError('product not loaded: $productId');
    // Subscriptions are bought as non-consumables in this plugin.
    await _iap.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: d),
    );
  }

  @override
  Future<void> restore() => _iap.restorePurchases();

  @override
  Stream<List<StorePurchase>> get purchases => _iap.purchaseStream.map(
    (list) => [
      for (final p in list)
        StorePurchase(
          productId: p.productID,
          status: switch (p.status) {
            PurchaseStatus.pending => StorePurchaseStatus.pending,
            PurchaseStatus.purchased => StorePurchaseStatus.purchased,
            PurchaseStatus.restored => StorePurchaseStatus.restored,
            PurchaseStatus.error => StorePurchaseStatus.error,
            PurchaseStatus.canceled => StorePurchaseStatus.canceled,
          },
          error: p.error?.message,
          complete: p.pendingCompletePurchase
              ? () => _iap.completePurchase(p)
              : null,
        ),
    ],
  );
}

enum PurchaseState { idle, loading, unavailable, pending, success, error }

/// Buys and restores premium and keeps [Preferences] up to date with the
/// last store confirmation (the entitlements read it from there).
class PurchaseService {
  PurchaseService(this._prefs, this._store, {this.refreshOnStart = false});

  final PreferencesRepository _prefs;
  final StoreGateway _store;

  /// Check at launch that the subscription is still active (Android: the
  /// store answers without asking anything to the teacher).
  final bool refreshOnStart;

  final ValueNotifier<PurchaseState> state = ValueNotifier(PurchaseState.idle);
  final ValueNotifier<Map<PremiumPeriod, StoreProduct>> products =
      ValueNotifier(const {});
  String? lastError;

  StreamSubscription<List<StorePurchase>>? _sub;
  bool _sawActive = false;

  Future<void> start() async {
    _sub ??= _store.purchases.listen(_onPurchases, onError: (_) {});
    if (!await _store.isAvailable()) {
      state.value = PurchaseState.unavailable;
      return;
    }
    await loadProducts();
    if (refreshOnStart) await refresh();
  }

  Future<void> loadProducts() async {
    try {
      final list = await _store.products(PremiumProducts.ids);
      products.value = {
        for (final p in list) ?PremiumProducts.periodOf(p.id): p,
      };
    } on Object catch (e) {
      lastError = '$e';
    }
  }

  /// Asks the store which subscriptions are active; if none is, premium
  /// ends now (instead of waiting for the grace period).
  Future<void> refresh({Duration settle = const Duration(seconds: 3)}) async {
    _sawActive = false;
    try {
      await _store.restore();
    } on Object {
      return; // No answer (offline): keep the last confirmation.
    }
    await Future<void>.delayed(settle);
    if (!_sawActive) {
      await _prefs.setAll({
        Preferences.kPremiumProduct: null,
        Preferences.kPremiumVerifiedAt: null,
      });
    }
  }

  Future<void> buy(PremiumPeriod period) async {
    lastError = null;
    state.value = PurchaseState.loading;
    try {
      await _store.buy(PremiumProducts.idOf(period));
    } on Object catch (e) {
      lastError = '$e';
      state.value = PurchaseState.error;
    }
  }

  Future<void> restore() async {
    lastError = null;
    state.value = PurchaseState.loading;
    _sawActive = false;
    try {
      await _store.restore();
    } on Object catch (e) {
      lastError = '$e';
      state.value = PurchaseState.error;
      return;
    }
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!_sawActive && state.value == PurchaseState.loading) {
      state.value = PurchaseState.idle;
    }
  }

  Future<void> _onPurchases(List<StorePurchase> list) async {
    for (final p in list) {
      if (!PremiumProducts.ids.contains(p.productId)) continue;
      switch (p.status) {
        case StorePurchaseStatus.pending:
          state.value = PurchaseState.pending;
        case StorePurchaseStatus.purchased || StorePurchaseStatus.restored:
          _sawActive = true;
          await _prefs.setAll({
            Preferences.kPremiumProduct: p.productId,
            Preferences.kPremiumVerifiedAt: DateTime.now()
                .toUtc()
                .toIso8601String(),
          });
          state.value = PurchaseState.success;
        case StorePurchaseStatus.error:
          lastError = p.error;
          state.value = PurchaseState.error;
        case StorePurchaseStatus.canceled:
          state.value = PurchaseState.idle;
      }
      await p.complete?.call();
    }
  }

  void dispose() {
    _sub?.cancel();
    state.dispose();
    products.dispose();
  }
}

final purchaseServiceProvider = Provider<PurchaseService>((ref) {
  final service = PurchaseService(
    ref.watch(preferencesRepositoryProvider),
    InAppPurchaseGateway(),
    refreshOnStart: defaultTargetPlatform == TargetPlatform.android,
  );
  ref.onDispose(service.dispose);
  return service;
});
