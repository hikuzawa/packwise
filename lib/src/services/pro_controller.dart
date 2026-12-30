import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../l10n/app_l10n.dart';
import 'settings_service.dart';

enum ProStatusCode {
  checkFailed,
  storeUnavailable,
  productNotFound,
  purchaseStartFailed,
  restoreUnavailable,
  restored,
  restoredThanks,
  noPurchaseFound,
  restoreFailed,
  purchasedThanks,
  purchaseError,
  purchaseCanceled,
}

/// 非消耗型・買い切りプラン「PackWise Pro（¥500 / $2.99）」の StoreKit 連携コントローラー。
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

  static const String defaultProductId = 'com.hikuzawa.packwise.pro';
  static const String _envProductId = String.fromEnvironment(
    'PACKWISE_PRO_PRODUCT_ID',
    defaultValue: '',
  );
  static String get productId {
    final trimmed = _envProductId.trim();
    return trimmed.isEmpty ? defaultProductId : trimmed;
  }
  static const String fallbackPriceLabel = '¥500';
  static const String fallbackPriceLabelEn = '\$2.99';

  final SettingsService _settingsService;
  final bool _enableStoreListener;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  Timer? _restoreTimer;

  bool _isPro = false;
  bool _isBusy = false;
  bool _storeAvailable = false;
  ProductDetails? _productDetails;
  ProStatusCode? _statusCode;

  bool get isPro => _isPro;
  bool get isBusy => _isBusy;
  bool get storeAvailable => _storeAvailable;
  String get priceLabel => _productDetails?.price ?? fallbackPriceLabel;
  ProStatusCode? get statusCode => _statusCode;
  String? get statusMessage => localizedStatusMessage(AppL10n.ja);

  String localizedPriceLabel(AppL10n l10n) {
    return _productDetails?.price ??
        (l10n.isEnglish ? fallbackPriceLabelEn : fallbackPriceLabel);
  }

  String? localizedStatusMessage(AppL10n l10n) {
    final code = _statusCode;
    if (code == null) return null;
    if (l10n.isEnglish) {
      switch (code) {
        case ProStatusCode.checkFailed:
          return 'Could not verify purchase status. Please try again later.';
        case ProStatusCode.storeUnavailable:
          return 'Could not connect to the App Store. Please try on a real device or TestFlight.';
        case ProStatusCode.productNotFound:
          return 'Could not load product info from the App Store. Please check your connection.';
        case ProStatusCode.purchaseStartFailed:
          return 'Could not start the purchase. Please try again.';
        case ProStatusCode.restoreUnavailable:
          return 'Restore is available when connected to the App Store.';
        case ProStatusCode.restored:
          return 'PackWise Pro has been restored.';
        case ProStatusCode.restoredThanks:
          return 'PackWise Pro restored! Thank you.';
        case ProStatusCode.noPurchaseFound:
          return 'No previous Pro purchase was found.';
        case ProStatusCode.restoreFailed:
          return 'Failed to restore purchases.';
        case ProStatusCode.purchasedThanks:
          return 'PackWise Pro unlocked! Thank you for your support.';
        case ProStatusCode.purchaseError:
          return 'An error occurred during purchase. Please try again.';
        case ProStatusCode.purchaseCanceled:
          return 'Purchase was canceled.';
      }
    }
    switch (code) {
      case ProStatusCode.checkFailed:
        return '購入状態の確認に失敗しました。時間をおいて再度お試しください。';
      case ProStatusCode.storeUnavailable:
        return 'ストアに接続できませんでした。実機または TestFlight でお試しください。';
      case ProStatusCode.productNotFound:
        return 'App Store から商品情報を取得できませんでした。通信状況をご確認ください。';
      case ProStatusCode.purchaseStartFailed:
        return '購入手続きを開始できませんでした。再度お試しください。';
      case ProStatusCode.restoreUnavailable:
        return '復元機能は App Store 接続環境で利用できます。';
      case ProStatusCode.restored:
        return 'Pro版を復元しました。';
      case ProStatusCode.restoredThanks:
        return 'Pro版を復元しました！ありがとうございます。';
      case ProStatusCode.noPurchaseFound:
        return '復元対象の購入履歴が見つかりませんでした。';
      case ProStatusCode.restoreFailed:
        return '購入の復元に失敗しました。';
      case ProStatusCode.purchasedThanks:
        return 'Pro版を有効にしました！応援ありがとうございます。';
      case ProStatusCode.purchaseError:
        return '購入処理でエラーが発生しました。再度お試しください。';
      case ProStatusCode.purchaseCanceled:
        return '購入がキャンセルされました。';
    }
  }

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
          _statusCode = ProStatusCode.checkFailed;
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

  Future<bool> _ensureStoreReady(InAppPurchase iap) async {
    if (_subscription != null) return true;
    final available = await iap.isAvailable();
    _storeAvailable = available;
    if (!available) return false;
    _subscription = iap.purchaseStream.listen(
      _handlePurchases,
      onError: (Object error) {
        _isBusy = false;
        _statusCode = ProStatusCode.checkFailed;
        notifyListeners();
      },
    );
    return true;
  }

  Future<void> buyPro() async {
    if (_isPro || _isBusy) return;
    if (!_enableStoreListener || kIsWeb) {
      _statusCode = ProStatusCode.storeUnavailable;
      notifyListeners();
      return;
    }
    _isBusy = true;
    _statusCode = null;
    notifyListeners();
    try {
      final iap = InAppPurchase.instance;
      if (!await _ensureStoreReady(iap)) {
        _isBusy = false;
        _statusCode = ProStatusCode.storeUnavailable;
        notifyListeners();
        return;
      }
      if (_productDetails == null) {
        final response = await iap.queryProductDetails({productId});
        if (response.productDetails.isNotEmpty) {
          _productDetails = response.productDetails.first;
        }
      }
      final product = _productDetails;
      if (product == null) {
        _isBusy = false;
        _statusCode = ProStatusCode.productNotFound;
        notifyListeners();
        return;
      }
      final param = PurchaseParam(productDetails: product);
      final started = await iap.buyNonConsumable(purchaseParam: param);
      if (!started) {
        _isBusy = false;
        _statusCode = ProStatusCode.purchaseStartFailed;
        notifyListeners();
      }
    } catch (_) {
      _isBusy = false;
      _statusCode = ProStatusCode.purchaseStartFailed;
      notifyListeners();
    }
  }

  Future<void> restorePurchases() async {
    if (_isBusy) return;
    if (!_enableStoreListener || kIsWeb) {
      _statusCode = ProStatusCode.restoreUnavailable;
      notifyListeners();
      return;
    }
    _isBusy = true;
    _statusCode = null;
    notifyListeners();
    try {
      final iap = InAppPurchase.instance;
      if (!await _ensureStoreReady(iap)) {
        _isBusy = false;
        _statusCode = ProStatusCode.storeUnavailable;
        notifyListeners();
        return;
      }
      await iap.restorePurchases();
      _restoreTimer?.cancel();
      _restoreTimer = Timer(const Duration(seconds: 3), () {
        if (_isBusy) {
          _isBusy = false;
          _statusCode ??=
              _isPro ? ProStatusCode.restored : ProStatusCode.noPurchaseFound;
          notifyListeners();
        }
      });
    } catch (_) {
      _isBusy = false;
      _statusCode = ProStatusCode.restoreFailed;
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
          _statusCode = details.status == PurchaseStatus.restored
              ? ProStatusCode.restoredThanks
              : ProStatusCode.purchasedThanks;
        case PurchaseStatus.error:
          _restoreTimer?.cancel();
          _isBusy = false;
          _statusCode = ProStatusCode.purchaseError;
        case PurchaseStatus.canceled:
          _restoreTimer?.cancel();
          _isBusy = false;
          _statusCode = ProStatusCode.purchaseCanceled;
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
