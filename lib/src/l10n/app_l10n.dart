import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// PackWise の日本語（ja）・英語（en）バイリンガルローカライゼーション。
class AppL10n {
  final Locale locale;

  const AppL10n(this.locale);

  static const AppL10n ja = AppL10n(Locale('ja'));
  static const AppL10n en = AppL10n(Locale('en'));

  static const List<Locale> supportedLocales = [
    Locale('ja'),
    Locale('en'),
  ];

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  static AppL10n fromLocale(Locale locale) {
    return locale.languageCode == 'ja' ? ja : en;
  }

  static AppL10n of(BuildContext context) {
    final loaded = Localizations.of<AppL10n>(context, AppL10n);
    if (loaded != null) return loaded;
    final locale = Localizations.maybeLocaleOf(context);
    return locale?.languageCode == 'en' ? en : ja;
  }

  bool get isJapanese => locale.languageCode == 'ja';
  bool get isEnglish => !isJapanese;

  String _t(String jaText, String enText) => isJapanese ? jaText : enText;

  // --- App / Common ---
  String get appTitle =>
      _t('PackWise - スマートな持ち物リスト', 'PackWise - Smart Packing List');
  String get worksOffline => _t('オフライン動作', 'Works Offline');
  String get cancel => _t('キャンセル', 'Cancel');
  String get save => _t('保存', 'Save');
  String get done => _t('決定', 'Done');
  String get delete => _t('削除', 'Delete');
  String get close => _t('閉じる', 'Close');
  String get undo => _t('戻す', 'Undo');
  String get allLabel => _t('すべて', 'All');
  String get noLimit => _t('制限なし', 'No Limit');
  String get customTag => _t('カスタム', 'Custom');

  // --- Bottom Navigation ---
  String get tabTrips => _t('旅行', 'Trips');
  String get tabTemplates => _t('テンプレート', 'Templates');
  String get tabSettings => _t('設定', 'Settings');

  // --- Date & Duration ---
  String formatFullDate(DateTime date) {
    if (isJapanese) {
      return DateFormat('yyyy/MM/dd (E)', 'ja_JP').format(date);
    }
    return DateFormat('EEE, MMM d, yyyy', 'en_US').format(date);
  }

  String formatShortDate(DateTime date) {
    if (isJapanese) {
      return DateFormat('M/d', 'ja_JP').format(date);
    }
    return DateFormat('MMM d', 'en_US').format(date);
  }

  String formatYmdDate(DateTime date) {
    if (isJapanese) {
      return DateFormat('yyyy/MM/dd', 'ja_JP').format(date);
    }
    return DateFormat('MMM d, yyyy', 'en_US').format(date);
  }

  String durationDaysLabel(int days) {
    if (isJapanese) return '$days日間';
    return days == 1 ? '1 day' : '$days days';
  }

  String countdownLabel(int days) {
    if (isJapanese) {
      if (days > 0) return 'あと$days日';
      if (days == 0) return '本日出発';
      return '出発済み';
    }
    if (days > 0) return days == 1 ? 'In 1 day' : 'In $days days';
    if (days == 0) return 'Departs today';
    return 'Departed';
  }

  // --- Domain Values (canonical JA keys -> display labels) ---
  String categoryLabel(String category) {
    if (isJapanese) return category;
    switch (category) {
      case '必須':
        return 'Essentials';
      case '衣類':
        return 'Clothing';
      case '洗面用具':
        return 'Toiletries';
      case 'ガジェット':
        return 'Gadgets';
      case 'ビジネス':
        return 'Business';
      case 'その他':
        return 'Other';
      default:
        return category;
    }
  }

  String purposeLabel(String purpose) {
    if (isJapanese) return purpose;
    switch (purpose) {
      case '観光':
        return 'Sightseeing';
      case '出張':
      case 'ビジネス':
        return 'Business';
      case 'アウトドア':
        return 'Outdoors';
      case '帰省':
        return 'Family Visit';
      default:
        return purpose;
    }
  }

  String climateLabel(String climate) {
    if (isJapanese) return climate;
    switch (climate) {
      case '暖かい':
        return 'Warm';
      case '涼しい':
        return 'Cool';
      case '寒い':
        return 'Cold';
      case '雨':
        return 'Rainy';
      default:
        return climate;
    }
  }

  String templateTagLabel(String tag) {
    if (isJapanese) return tag;
    switch (tag) {
      case 'カスタム':
        return 'Custom';
      case '出張':
      case 'ビジネス':
        return 'Business';
      case '観光':
        return 'Sightseeing';
      case 'アウトドア':
        return 'Outdoors';
      case '帰省':
        return 'Family Visit';
      case 'LCC機内':
        return 'LCC Carry-on';
      case '常備・防災':
        return 'Emergency';
      default:
        return tag;
    }
  }

  String weightPresetLabel(int grams) {
    switch (grams) {
      case 7000:
        return _t('LCC機内', 'LCC Carry-on');
      case 10000:
        return _t('一般機内', 'Carry-on');
      case 20000:
        return _t('預け入れ', 'Checked Bag');
      case 0:
      default:
        return noLimit;
    }
  }

  String weightPresetDisplay(int grams) {
    switch (grams) {
      case 7000:
        return isJapanese ? '7 kg' : '7 kg / 15.4 lb';
      case 10000:
        return isJapanese ? '10 kg' : '10 kg / 22 lb';
      case 20000:
        return isJapanese ? '20 kg' : '20 kg / 44 lb';
      case 0:
      default:
        return '∞';
    }
  }

  // --- Home / Trip List Screen ---
  String get nextDeparture => _t('次の出発', 'Next Trip');
  String get viewDetails => _t('詳細を見る', 'View Details');
  String get otherTrips => _t('その他の旅行', 'Other Trips');
  String get createNewTrip => _t('新しい旅を作成', 'New Trip');
  String get noTripsTitle => _t('まだ旅行が登録されていません', 'No trips yet');
  String get noTripsSubtitle => _t(
        '目的・気候・日数を選ぶだけで\n持ち物リストと重量を自動計算します。',
        'Choose your purpose, weather, and trip length\nto auto-generate your packing list & weight.',
      );
  String get createFirstTrip => _t('最初の旅を作成', 'Create First Trip');
  String get saveAsTemplate => _t('テンプレートに保存', 'Save as Template');
  String get freeTemplateLimitMessage => _t(
        '無料プランはテンプレート3件までです。設定タブのProで無制限保存できます',
        'Free plan supports up to 3 templates. Upgrade to Pro in Settings for unlimited templates.',
      );
  String savedAsTemplateMessage(String name) =>
      _t('「$name」をテンプレートに保存しました', 'Saved "$name" as a template');
  String get deleteTripTitle => _t('旅行の削除', 'Delete Trip');
  String deleteTripMessage(String name) => _t(
        '「$name」を削除してもよろしいですか？\nこの操作は取り消せません。',
        'Delete "$name"?\nThis action cannot be undone.',
      );
  String deletedTripMessage(String name) =>
      _t('「$name」を削除しました', 'Deleted "$name"');
  String get packingReady => _t('準備完了', 'Ready');
  String weightOverShort(String formattedWeight) =>
      _t('$formattedWeight 超過', '$formattedWeight over');
  String weightRemainingShort(String formattedWeight) =>
      _t('残り $formattedWeight', '$formattedWeight left');
  String get noLimitSet => _t('上限設定なし', 'No limit set');
  String packingProgressLabel(int percent, int packed, int total) => _t(
        'パッキング $percent% ($packed/$total個)',
        'Packed $percent% ($packed/$total)',
      );
  String itemsRemainingLabel(int remaining) =>
      _t('残り $remaining個', '$remaining left');
  String get bagWeightLabel => _t('手荷物重量', 'Bag Weight');
  String ringCountLabel(int packed, int total) =>
      _t('$packed/$total個', '$packed/$total');

  // --- Create Trip Screen ---
  String get basicInfoSection => _t('基本情報', 'Trip Details');
  String get tripNameLabel => _t('旅行名', 'Trip Name');
  String get tripNameHint =>
      _t('例: 沖縄・那覇 3泊4日', 'e.g. Tokyo 4-Day Trip');
  String get tripNameRequired =>
      _t('旅行名を入力してください', 'Please enter a trip name');
  String get departureDateLabel => _t('出発日', 'Departure');
  String get durationLabel => _t('日数', 'Duration');
  String get tripPurposeSection => _t('旅行の目的', 'Trip Purpose');
  String get localClimateSection => _t('現地の気候', 'Expected Weather');
  String get weightLimitPresetSection =>
      _t('重量制限プリセット', 'Weight Limit Presets');
  String get bagTagBadge => _t('手荷物タグ', 'Bag Tag');
  String get setWeightLimitTitle => _t('重量制限を設定', 'Set Weight Limit');
  String customLimitSummary(int grams) {
    final value = grams > 0 ? '${grams}g' : noLimit;
    return _t('詳細入力（グラム）: $value', 'Custom limit (grams): $value');
  }

  String get editArrow => _t('編集 >', 'Edit >');
  String autoGeneratePreview(
    String purpose,
    String climate,
    int days,
    int count,
  ) {
    final p = purposeLabel(purpose);
    final c = climateLabel(climate);
    final d = durationDaysLabel(days);
    return _t(
      '✨ $p × $c × $d に最適な約$countアイテムを自動生成',
      '✨ Auto-generates ~$count items for $p · $c · $d',
    );
  }

  String get generatePackingListButton =>
      _t('持ち物リストを自動生成', 'Generate Packing List');

  // --- Trip Detail Screen ---
  String get packingListTitle => _t('パッキングリスト', 'Packing List');
  String get tripNotFound =>
      _t('該当する旅行データが見つかりません', 'Trip not found');
  String tripDetailSubtitle(
    DateTime departureDate,
    int durationDays,
    String purpose,
    String climate,
  ) {
    final date = formatShortDate(departureDate);
    final dur = durationDaysLabel(durationDays);
    final p = purposeLabel(purpose);
    final c = climateLabel(climate);
    return _t(
      '$date出発 ・ $dur ・ $p ・ $c',
      'Departs $date · $dur · $p · $c',
    );
  }

  String get changeLimitButton => _t('制限変更', 'Limit');
  String get exportCsvMenu => _t('CSV書き出し', 'Export CSV');
  String get unpackedOnlyLabel => _t('未完了のみ', 'Unpacked');
  String get noUnpackedItems =>
      _t('未完了のアイテムはありません', 'All items are packed!');
  String get noMatchingItems =>
      _t('該当するアイテムがありません', 'No matching items');
  String categoryProgressMeta(int packed, int total, String weightText) => _t(
        '$packed/$total完了 ・ $weightText',
        '$packed/$total packed · $weightText',
      );
  String deletedItemMessage(String name) =>
      _t('「$name」を削除しました', 'Deleted "$name"');
  String get addItemButton => _t('アイテム追加', 'Add Item');
  String csvProRequiredMessage(String priceLabel) => _t(
        'CSV書き出しは PackWise Pro（買い切り $priceLabel）で利用できます',
        'CSV export is available with PackWise Pro ($priceLabel one-time).',
      );
  String get csvExportFailed => _t('CSV書き出しに失敗しました', 'Failed to export CSV');
  String weightOverBanner(bool isLcc, String formattedOver) {
    if (isJapanese) {
      final label = isLcc ? 'LCC上限' : '上限';
      return '⚠️ $labelを +$formattedOver 超過中';
    }
    final label = isLcc ? 'LCC limit' : 'limit';
    return '⚠️ +$formattedOver over $label';
  }

  String weightUnderBanner(String formattedRemaining) => _t(
        'あと $formattedRemaining 余裕あり',
        '$formattedRemaining remaining',
      );
  String get unlimitedBanner => _t(
        '重量制限なし（自由入力で上限設定可）',
        'No weight limit (tap Limit to set one)',
      );
  String decrementItemSemantics(String name) =>
      _t('$nameを減らす', 'Decrease $name');
  String incrementItemSemantics(String name) =>
      _t('$nameを増やす', 'Increase $name');

  // --- Add / Edit Item Sheet ---
  String get editItemTitle => _t('アイテムを編集', 'Edit Item');
  String get addItemTitle => _t('アイテムを追加', 'Add Item');
  String get commonItemWeightsTitle => _t(
        'よくある持ち物の重さ目安（1タップ入力）',
        'Common Item Weights (1-Tap Fill)',
      );
  String get itemNameLabel => _t('品名', 'Item Name');
  String get itemNameHint =>
      _t('例: Tシャツ、折りたたみ傘', 'e.g. T-Shirt, Compact Umbrella');
  String get itemNameRequired =>
      _t('品名を入力してください', 'Please enter an item name');
  String get categoryFieldLabel => _t('カテゴリ', 'Category');
  String get unitWeightFieldLabel => _t('重さ (1個あたり)', 'Weight (per item)');
  String get weightRequired => _t('重さを入力', 'Enter weight');
  String get weightInvalid => _t('0以上の数値', '0 or more');
  String get quantityLabel => _t('個数', 'Qty');
  String get weightChangeLabel => _t('変更後の増減:', 'Weight change:');
  String get addedWeightLabel => _t('追加重量:', 'Added weight:');
  String weightDeltaBreakdown(int deltaGrams, int unitGrams, int count) {
    final sign = deltaGrams >= 0 ? '+' : '';
    return _t(
      '$sign${deltaGrams}g（${unitGrams}g × $count個）',
      '$sign${deltaGrams}g (${unitGrams}g × $count)',
    );
  }

  String totalWeightPreview(String totalText, String? limitText) {
    final suffix = limitText != null ? ' / $limitText' : '';
    return _t('合計: $totalText$suffix', 'Total: $totalText$suffix');
  }

  String get statusOverLimit => _t('● 超過注意', '● Over limit');
  String get statusWithinLimit => _t('● 余裕あり', '● Within limit');
  String saveChangesWithWeight(int grams) =>
      _t('変更を保存 (${grams}g)', 'Save Changes (${grams}g)');
  String addItemWithWeight(int grams) =>
      _t('アイテムを追加 (+${grams}g)', 'Add Item (+${grams}g)');

  // --- Weight Limit Sheet ---
  String get changeWeightLimitTitle => _t('重量制限を変更', 'Change Weight Limit');
  String get weightLimitInvalidMessage => _t(
        '0以上の整数（グラム）を入力してください',
        'Please enter a non-negative whole number (grams)',
      );
  String get customGramsLabel => _t('詳細入力（グラム）', 'Custom Limit (grams)');
  String get customGramsHint => _t(
        '空欄で制限なし（例: 7000）',
        'Leave blank for no limit (e.g. 7000)',
      );
  String get applyLimitButton => _t('この制限を適用', 'Apply Limit');

  // --- Templates Screen ---
  String get createTemplateButton => _t('テンプレート作成', 'New Template');
  String get myTemplatesTitle => _t('マイテンプレート', 'My Templates');
  String templatesCountLabel(int count, bool isPro, int freeLimit) {
    if (isPro) {
      return _t('$count件（無制限）', '$count (Unlimited)');
    }
    return _t('$count / $freeLimit件', '$count / $freeLimit');
  }

  String get noTemplatesYet =>
      _t('テンプレートがまだありません', 'No templates yet');
  String templateMetaSummary(int itemCount, String weightText) => _t(
        '$itemCountアイテム ・ $weightText',
        '$itemCount items · $weightText',
      );
  String withinLimitBadge(String limitText) =>
      _t('$limitText以内', 'Under $limitText');
  String get useTemplateButton => _t('使う', 'Use');
  String get templatesTipText => _t(
        '旅行カードの「…」や詳細画面メニューからも、今の持ち物リストをテンプレート保存できます。',
        'You can also save any trip as a template from the "..." menu on a trip card or packing list.',
      );
  String useTemplateSheetTitle(String name) =>
      _t('「$name」から作成', 'Create from "$name"');
  String departureFieldText(String formattedDate) =>
      _t('出発日: $formattedDate', 'Departure: $formattedDate');
  String get createTripFromTemplateButton =>
      _t('このテンプレートで作成', 'Create Trip from Template');
  String get createTemplateSheetTitle =>
      _t('新しいテンプレートを作成', 'Create New Template');
  String get templateNameFieldLabel => _t('テンプレート名', 'Template Name');
  String get templateNameHint => _t('例: 温泉1泊セット', 'e.g. Weekend Getaway');
  String get tagFieldLabel => _t('タグ', 'Tag');
  String get tagFieldHint => _t('例: 温泉・週末', 'e.g. Weekend');
  String get createTemplateSubmit => _t('テンプレートを作成', 'Create Template');
  String get deleteTemplateTitle => _t('テンプレート削除', 'Delete Template');
  String deleteTemplateMessage(String name) =>
      _t('「$name」を削除しますか？', 'Delete "$name"?');

  // --- Pro Upgrade Card ---
  String proBadgeLabel(bool isPro, String priceLabel) {
    if (isPro) return _t('有効化済み', 'Active');
    return _t(
      '買い切り $priceLabel・サブスクなし',
      '$priceLabel One-Time · No Sub',
    );
  }

  String get proBenefitNoAds =>
      _t('広告・PRカードを完全非表示', 'Hide all ads & PR cards');
  String get proBenefitTemplates =>
      _t('マイテンプレート無制限保存', 'Unlimited custom templates');
  String get proBenefitCsv =>
      _t('CSV書き出し・バックアップ', 'CSV export & backup');
  String get upgradeToProButton => _t('Proにアップグレード', 'Upgrade to Pro');
  String get restorePurchaseButton => _t('購入を復元', 'Restore Purchase');
  String get proUnlockedMessage => _t(
        'すべてのPro機能をご利用いただけます。',
        'All Pro features are unlocked.',
      );

  // --- Settings Screen ---
  String get displayAndPackingSection =>
      _t('表示・パッキング設定', 'Display & Packing');
  String get languageSettingLabel => _t('言語', 'Language');
  String get languageAuto => _t('自動', 'Auto');
  String get languageJa => _t('日本語', 'JA');
  String get languageEn => 'EN';
  String get weightUnitLabel => _t('重量の表示単位', 'Weight Unit');
  String get defaultWeightLimitLabel =>
      _t('既定の重量制限', 'Default Weight Limit');
  String get hapticsLabel =>
      _t('チェック時の振動（ハプティクス）', 'Haptic Feedback');
  String get prDisplayLabel => _t('予約・ギアPR表示', 'Travel & Gear PR Cards');
  String prDisplayStatus(bool isPro) => isPro
      ? _t('OFF（Pro有効）', 'OFF (Pro)')
      : _t('ON（Proで非表示）', 'ON (Hide w/ Pro)');
  String get dataAndOfflineSection => _t('データ・オフライン管理', 'Data & Offline');
  String get storageModeLabel => _t('データ保存方式', 'Storage');
  String get storageOfflineBadge =>
      _t('完全オフライン（端末内）', '100% Offline (On-Device)');
  String get savedDataLabel => _t('保存済みデータ', 'Saved Data');
  String savedDataSummary(int trips, int templates) => _t(
        '旅行 $trips件 ・ テンプレート $templates件',
        '$trips trips · $templates templates',
      );
  String get exportCsvBackupLabel =>
      _t('CSVバックアップ書き出し', 'Export CSV Backup');
  String get resetAllDataLabel => _t('すべてのデータを初期化', 'Reset All Data');
  String get aboutAndSupportSection => _t('アプリ情報・サポート', 'About & Support');
  String get writeReviewLabel =>
      _t('App Storeでレビューを書く', 'Write an App Store Review');
  String get prDisclosureLabel =>
      _t('PR・アフィリエイト表記について', 'Affiliate & PR Disclosure');
  String get prDisclosureBody => _t(
        'PackWise では、アプリ内の「旅サポート」「おすすめギア」カードに外部サービス（じゃらん・Amazon 等）へのアフィリエイトリンクを含む場合があります。\n\n'
            '・対象カードにはすべて「PR」バッジを明記しています。\n'
            '・PackWise Pro（買い切り）をご購入いただくと、これらの PR カードはすべて非表示になります。\n'
            '・オフライン時は外部リンク先へアクセスしません。',
        'PackWise may include affiliate links to external travel gear retailers (such as Amazon) on "Travel Gear" recommendation cards.\n\n'
            '• All promotional cards are clearly marked with a "PR" badge.\n'
            '• Upgrading to PackWise Pro (one-time purchase) hides all PR cards.\n'
            '• PackWise never connects to external services while offline.',
      );
  String get privacyPolicyLabel =>
      _t('プライバシーポリシー・利用規約', 'Privacy Policy & Terms');
  String get privacyPolicyBody => _t(
        'PackWise は旅行データ・持ち物リスト・テンプレート・設定をすべて端末内のローカルデータベース（Hive）にのみ保存します。\n\n'
            'アカウント登録や外部サーバーへの持ち物データ送信は一切行いません。CSVバックアップ書き出しはユーザーご自身の操作で共有シート経由でのみ実行されます。',
        'PackWise stores all trips, packing lists, templates, and preferences exclusively in local on-device storage (Hive).\n\n'
            'No account sign-up is required and your packing data is never sent to external servers. CSV backups are exported only when you explicitly share them.',
      );
  String get versionLabel => _t('バージョン', 'Version');
  String csvBackupProRequiredMessage(String priceLabel) => _t(
        'CSVバックアップ書き出しは PackWise Pro（買い切り $priceLabel）で利用できます',
        'CSV backup export is available with PackWise Pro ($priceLabel one-time).',
      );
  String get csvBackupFailed =>
      _t('CSVバックアップの書き出しに失敗しました', 'Failed to export CSV backup');
  String get reviewAfterReleaseMessage => _t(
        'ストア公開後にレビュー画面を開けます',
        'App Store review will be available after release.',
      );
  String get resetAllDialogMessage => _t(
        '登録済みの旅行データ・カスタムテンプレート・設定を初期状態に戻します。よろしいですか？\n（PackWise Pro の購入状態は保持されます）',
        'Reset all trips, custom templates, and settings to their defaults?\n(Your PackWise Pro purchase status will be preserved.)',
      );
  String get resetAllConfirmButton => _t('初期化する', 'Reset');
  String get dataResetDoneMessage =>
      _t('データを初期化しました', 'All data has been reset');

  // --- Affiliate / PR Cards ---
  String homeTravelSupportHeading(String? destination) {
    if (destination != null && destination.trim().isNotEmpty) {
      return _t('$destinationの旅サポート', 'Travel Gear for $destination');
    }
    return _t('旅サポート', 'Travel Gear Picks');
  }

  String detailGearHeading(bool isOverWeight) => isOverWeight
      ? _t('超過対策・買い足しギア', 'Overweight Fixes & Travel Gear')
      : _t('旅の快適おすすめギア', 'Recommended Travel Gear');
  String get viewOnAmazon => _t('Amazonで見る ↗', 'View on Amazon ↗');
  String get browserLaunchFailed => _t(
        '外部ブラウザを開けませんでした。通信環境をご確認ください',
        'Could not open browser. Please check your internet connection.',
      );

  // --- CSV ---
  String get csvShareSubject =>
      _t('PackWise CSVバックアップ', 'PackWise CSV Backup');
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'ja' || locale.languageCode == 'en';

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(AppL10n.fromLocale(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppL10n> old) => false;
}
