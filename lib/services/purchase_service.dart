import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'ad_service.dart';

class PurchaseService extends ChangeNotifier {
  static final PurchaseService _instance = PurchaseService._internal();
  factory PurchaseService() => _instance;
  PurchaseService._internal();

  // 広告削除の商品ID（Google Play Consoleで設定するID）
  static const String removeAdsProductId = 'remove_ads';

  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  bool _isAvailable = false;
  bool _isPurchasing = false;
  List<ProductDetails> _products = [];
  String? _errorMessage;

  bool get isAvailable => _isAvailable;
  bool get isPurchasing => _isPurchasing;
  List<ProductDetails> get products => _products;
  String? get errorMessage => _errorMessage;

  ProductDetails? get removeAdsProduct {
    try {
      return _products.firstWhere((p) => p.id == removeAdsProductId);
    } catch (e) {
      return null;
    }
  }

  Future<void> initialize() async {
    _isAvailable = await _inAppPurchase.isAvailable();
    if (!_isAvailable) {
      return;
    }

    _subscription = _inAppPurchase.purchaseStream.listen(
      _onPurchaseUpdate,
      onDone: _onDone,
      onError: _onError,
    );

    await _loadProducts();
    await _restorePurchases();
  }

  Future<void> _loadProducts() async {
    final response = await _inAppPurchase.queryProductDetails({removeAdsProductId});

    if (response.notFoundIDs.isNotEmpty) {
      debugPrint('Products not found: ${response.notFoundIDs}');
    }

    _products = response.productDetails;
    notifyListeners();
  }

  Future<void> _restorePurchases() async {
    await _inAppPurchase.restorePurchases();
  }

  Future<void> purchaseRemoveAds() async {
    final product = removeAdsProduct;
    if (product == null) {
      _errorMessage = '商品情報を取得できませんでした';
      notifyListeners();
      return;
    }

    _isPurchasing = true;
    _errorMessage = null;
    notifyListeners();

    final purchaseParam = PurchaseParam(productDetails: product);
    await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> restorePurchases() async {
    _isPurchasing = true;
    _errorMessage = null;
    notifyListeners();

    await _inAppPurchase.restorePurchases();

    _isPurchasing = false;
    notifyListeners();
  }

  void _onPurchaseUpdate(List<PurchaseDetails> purchaseDetailsList) async {
    for (var purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        _isPurchasing = true;
        notifyListeners();
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          _errorMessage = '購入に失敗しました';
          _isPurchasing = false;
          notifyListeners();
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
            purchaseDetails.status == PurchaseStatus.restored) {
          // 購入成功または復元成功
          if (purchaseDetails.productID == removeAdsProductId) {
            await AdService().removeAds();
          }
          _isPurchasing = false;
          notifyListeners();
        } else if (purchaseDetails.status == PurchaseStatus.canceled) {
          _isPurchasing = false;
          notifyListeners();
        }

        if (purchaseDetails.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchaseDetails);
        }
      }
    }
  }

  void _onDone() {
    _subscription?.cancel();
  }

  void _onError(dynamic error) {
    _errorMessage = 'エラーが発生しました';
    _isPurchasing = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
