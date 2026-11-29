import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:in_app_purchase/in_app_purchase.dart';

import 'config.dart';

typedef Emit = void Function(Map<String, dynamic> message);

/// Google Play Billing <-> game bridge.
/// Messages sent to the game: products, purchased, restored, vip, pending, canceled, error.
class IapService {
  IapService(this.emit);

  final Emit emit;
  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  final Map<String, ProductDetails> _products = {};
  bool _available = false;
  bool _sawVip = false;
  bool _silent = true; // true during the automatic restore at start-up (no toasts in the game)

  Future<void> init() async {
    _sub = _iap.purchaseStream.listen(
      _onPurchases,
      onError: (Object e) => emit({'type': 'error', 'msg': '$e'}),
    );
    _available = await _iap.isAvailable();
    if (!_available) return;
    await loadProducts();
    await restore(manual: false);
  }

  Future<void> loadProducts() async {
    if (!_available) return;
    final r = await _iap.queryProductDetails(BfConfig.allProductIds);
    _products
      ..clear()
      ..addEntries(r.productDetails.map((p) => MapEntry(p.id, p)));
    emit({
      'type': 'products',
      'items': r.productDetails
          .map((p) => {'id': p.id, 'title': p.title, 'price': p.price})
          .toList(),
    });
  }

  Future<void> buy(String id) async {
    final p = _products[id];
    if (!_available || p == null) {
      emit({'type': 'error', 'id': id, 'msg': 'unavailable'});
      return;
    }
    final param = PurchaseParam(productDetails: p);
    try {
      if (BfConfig.consumables.contains(id)) {
        await _iap.buyConsumable(purchaseParam: param); // autoConsume = true on Android
      } else {
        await _iap.buyNonConsumable(purchaseParam: param); // one-time products + subscriptions
      }
    } catch (e) {
      emit({'type': 'error', 'id': id, 'msg': '$e'});
    }
  }

  /// Re-delivers owned non-consumables and active subscriptions.
  Future<void> restore({bool manual = true}) async {
    if (!_available) return;
    _silent = !manual;
    _sawVip = false;
    await _iap.restorePurchases();
    await Future<void>.delayed(const Duration(seconds: 5));
    emit({'type': 'vip', 'active': _sawVip});
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final d in list) {
      switch (d.status) {
        case PurchaseStatus.pending:
          emit({'type': 'pending', 'id': d.productID});
          break;
        case PurchaseStatus.error:
          emit({'type': 'error', 'id': d.productID, 'msg': d.error?.message ?? ''});
          break;
        case PurchaseStatus.canceled:
          emit({'type': 'canceled', 'id': d.productID});
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final ok = await _verify(d);
          if (ok) {
            if (BfConfig.subscriptions.contains(d.productID)) _sawVip = true;
            final restored = d.status == PurchaseStatus.restored;
            emit({
              'type': restored ? 'restored' : 'purchased',
              'id': d.productID,
              'tx': d.purchaseID ?? d.verificationData.serverVerificationData.hashCode.toString(),
              if (restored) 'silent': _silent,
            });
          } else {
            emit({'type': 'error', 'id': d.productID, 'msg': 'verification failed'});
          }
          break;
      }
      if (d.pendingCompletePurchase) {
        await _iap.completePurchase(d); // acknowledges the purchase (required within 3 days)
      }
    }
  }

  /// Optional server-side verification (strongly recommended for real money).
  Future<bool> _verify(PurchaseDetails d) async {
    final url = BfConfig.verifyUrl;
    if (url == null) return true;
    try {
      final r = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'productId': d.productID,
              'token': d.verificationData.serverVerificationData,
              'source': d.verificationData.source,
              'packageName': BfConfig.packageId,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (r.statusCode != 200) return false;
      return (jsonDecode(r.body) as Map<String, dynamic>)['valid'] == true;
    } catch (_) {
      return false;
    }
  }

  void dispose() => _sub?.cancel();
}
