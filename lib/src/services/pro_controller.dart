import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import 'settings_service.dart';

/// 非消耗型・買い切りプラン「PackWise Pro（¥480）」の StoreKit 連携コントローラー。
///
/// 解放される機能：
/// 1. 広告・PR カードを完全非表示
/// 2. マイテンプレート無制限保存
/// 3. CSV 書き出し・バックアップ
class ProController extends ChangeNotifier {
  ProController(
    this._settingsService, {
    bool enableStoreListener = true,
  }) : _enableStoreListener = enableStoreListener;

  static const String productId = String.fromEnvironment(
    'PACKWISE_PRO_PRODUCT_ID',
    defaultValue: 'com.hikuzawa.packwise.pro',
  );
  static const String fallbackPriceLabel = '¥480';

  final SettingsService _settingsService;
  final bool _enableStoreListener;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  Timer? _restoreTimer;

  bool _isPro = false;
  bool _isBusy = false;
  bool _storeAvailable = false;
  ProductDetails? _productDetails;
  String? _statusMessage;

  bool get isPro => _isPro;
  bool get isBusy => _isBusy;
  bool get storeAvailable => _storeAvailable;
  String get priceLabel => _productDetails?.price ?? fallbackPriceLabel;
  String? get statusMessage => _statusMessage;

  Future<void> init() async {
    _isPro = _settingsService.loadSettings().isPro;
    notifyListeners();

    if (!_enableStoreListener || kIsWeb) return;
    try {
      final iap = InAppPurchase.instance;
      _storeAvailable = await iap.isAvailable();
      if (!_storeAvailable) {
        notifyListeners();
        return;
      }
      _subscription = iap.purchaseStream.listen(
        _handlePurchases,
        onError: (Object error) {
          _isBusy = false;
          _statusMessage = '購入状態の確認に失敗しました。時間をおいて再度お試しください。';
          notifyListeners();
        },
      );
      final response = await iap.queryProductDetails({productId});
      if (response.productDetails.isNotEmpty) {
        _productDetails = response.productDetails.first;
      }
      notifyListeners();
    } catch (_) {
      _storeAvailable = false;
      notifyListeners();
    }
  }

  Future<void> buyPro() async {
    if (_isPro || _isBusy) return;
    if (!_enableStoreListener || kIsWeb) {
      _statusMessage = 'ストアに接続できませんでした。実機または TestFlight でお試しください。';
      notifyListeners();
      return;
    }
    _isBusy = true;
    _statusMessage = null;
    notifyListeners();
    try {
      final iap = InAppPurchase.instance;
      if (_productDetails == null) {
        final response = await iap.queryProductDetails({productId});
        if (response.productDetails.isNotEmpty) {
          _productDetails = response.productDetails.first;
        }
      }
      final product = _productDetails;
      if (product == null) {
        _isBusy = false;
        _statusMessage = 'App Store から商品情報を取得できませんでした。通信状況をご確認ください。';
        notifyListeners();
        return;
      }
      final param = PurchaseParam(productDetails: product);
      await iap.buyNonConsumable(purchaseParam: param);
    } catch (_) {
      _isBusy = false;
      _statusMessage = '購入手続きを開始できませんでした。再度お試しください。';
      notifyListeners();
    }
  }

  Future<void> restorePurchases() async {
    if (_isBusy) return;
    if (!_enableStoreListener || kIsWeb) {
      _statusMessage = '復元機能は App Store 接続環境で利用できます。';
      notifyListeners();
      return;
    }
    _isBusy = true;
    _statusMessage = null;
    notifyListeners();
    try {
      await InAppPurchase.instance.restorePurchases();
      _restoreTimer?.cancel();
      _restoreTimer = Timer(const Duration(seconds: 3), () {
        if (_isBusy) {
          _isBusy = false;
          _statusMessage ??= _isPro
              ? 'Pro版を復元しました。'
              : '復元対象の購入履歴が見つかりませんでした。';
          notifyListeners();
        }
      });
    } catch (_) {
      _isBusy = false;
      _statusMessage = '購入の復元に失敗しました。';
      notifyListeners();
    }
  }

  Future<void> _handlePurchases(List<PurchaseDetails> detailsList) async {
    for (final details in detailsList) {
      if (details.productID != productId) continue;
      switch (details.status) {
        case PurchaseStatus.pending:
          _isBusy = true;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _unlockPro();
          _restoreTimer?.cancel();
          _isBusy = false;
          _statusMessage = details.status == PurchaseStatus.restored
              ? 'Pro版を復元しました！ありがとうございます。'
              : 'Pro版を有効にしました！応援ありがとうございます。';
        case PurchaseStatus.error:
          _restoreTimer?.cancel();
          _isBusy = false;
          _statusMessage = '購入処理でエラーが発生しました。再度お試しください。';
        case PurchaseStatus.canceled:
          _restoreTimer?.cancel();
          _isBusy = false;
          _statusMessage = '購入がキャンセルされました。';
      }
      if (details.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(details);
      }
      notifyListeners();
    }
  }

  Future<void> _unlockPro() async {
    _isPro = true;
    final current = _settingsService.loadSettings();
    await _settingsService.saveSettings(current.copyWith(isPro: true));
  }

  @visibleForTesting
  Future<void> setProForTesting(bool value) async {
    _isPro = value;
    final current = _settingsService.loadSettings();
    await _settingsService.saveSettings(current.copyWith(isPro: value));
    notifyListeners();
  }

  @override
  void dispose() {
    _restoreTimer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}
