// lib/utils/purchase_manager.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PurchaseManager {
  /// Singleton Instance
  static final PurchaseManager instance = PurchaseManager._internal();
  PurchaseManager._internal();

  final InAppPurchase _iap = InAppPurchase.instance;
  final String removeAdsProductId = "remove_ads_199"; // must match Play Console

  bool _isAvailable = false;
  bool _purchasePending = false;
  bool _adsRemoved = false;

  bool get isAvailable => _isAvailable;
  bool get purchasePending => _purchasePending;
  bool get adsRemoved => _adsRemoved;

  late StreamSubscription<List<PurchaseDetails>> _subscription;

  /// Initialize IAP and check saved purchase
  Future<void> init() async {
    _isAvailable = await _iap.isAvailable();

    // Load stored premium status
    final prefs = await SharedPreferences.getInstance();
    _adsRemoved = prefs.getBool("ads_removed") ?? false;

    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdated,
      onDone: () => _subscription.cancel(),
      onError: (error) => debugPrint("Purchase error: $error"),
    );

    if (!_adsRemoved) {
      await _restorePurchases();
    }
  }

  /// Start purchase flow
  Future<void> buyRemoveAds() async {
    final ProductDetailsResponse response =
    await _iap.queryProductDetails({removeAdsProductId});

    if (response.notFoundIDs.isNotEmpty) {
      debugPrint("❌ Product not found: $removeAdsProductId");
      return;
    }

    final productDetails = response.productDetails.first;
    final purchaseParam = PurchaseParam(productDetails: productDetails);
    _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  /// Restore past purchases
  Future<void> _restorePurchases() async {
    await _iap.restorePurchases();
  }

  /// Handle purchase updates
  void _onPurchaseUpdated(List<PurchaseDetails> purchases) async {
    for (var purchase in purchases) {
      if (purchase.productID == removeAdsProductId) {
        if (purchase.status == PurchaseStatus.purchased) {
          _adsRemoved = true;

          // ✅ Save permanently
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool("ads_removed", true);

          debugPrint("✅ Ads removed purchase successful");

          // Complete purchase
          _iap.completePurchase(purchase);
        } else if (purchase.status == PurchaseStatus.error) {
          debugPrint("❌ Purchase error: ${purchase.error}");
        }
      }
    }
  }

  void dispose() {
    _subscription.cancel();
  }
}
