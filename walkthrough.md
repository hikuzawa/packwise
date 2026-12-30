# 成果報告書 (Walkthrough) - PackWise

スマート旅行パッキング＆重量シミュレーターアプリ **PackWise** の UI/UX 全面リデザイン（「スマート・トラベルギア＆搭乗券」コンセプト）およびテスト検証内容のまとめです。

---

## 1. リデザイン概要（バージョン `1.1.0+2`）

- **カラーシステム**: オーシャンブルー `#0E6BA8` / ウォームサンド `#F7F6F2` / カード白 `#FFFFFF` / 本文 `#1A222C` / 補助 `#637080` / トラベルミント `#1A936F` / コーラルレッド `#E05A47`
- **ナビゲーション**: 下部 3 タブ（`旅行` / `テンプレート` / `設定`）の `MainShellScreen`（`IndexedStack`）
- **収益化（案A）**: 文脈連動ネイティブ PR カード（**じゃらん** 旅行予約 ＋ **Amazon** 軽量化ギア検索リンク）と **PackWise Pro（買い切り ¥500・StoreKit `in_app_purchase` 連携）**。ASP タグ（`AMAZON_ASSOCIATE_TAG` / `JALAN_VC_SID` / `JALAN_VC_PID` / `PACKWISE_PRO_PRODUCT_ID`）は `--dart-define` で注入し、ソースコードに直書きしません。
- **バックアップ**: **CSV 専用**（UTF-8 BOM 付き RFC 4180 形式、`path_provider` ＋ `share_plus` 共有シート）。
- **レビュー導線**: `in_app_review` によるネイティブ App Store レビュー呼び出し。
- **既存互換**: Hive 手動 `TypeAdapter`（`PackingItem`=0, `Trip`=1）および `DbService` / `TripProvider` の既存公開APIを維持。

---

## 2. 主な追加・更新ファイル

### テーマ・プリセット・モデル
- `lib/src/theme/app_theme.dart`: カラートークン・Material 3 ライトテーマ・等幅数字ヘルパー
- `lib/src/data/presets.dart`: カテゴリ・目的4種・気候4種・重量制限4種・アイテム重量目安8種・スターターテンプレート3件（`国内1泊出張` 3.8kg / `海外LCC 7kg` 6.2kg / `防災リュック` 5.1kg）
- `lib/src/models/packing_template.dart`: `PackingTemplate` モデル＆手動 Hive アダプター（`typeId: 2`）
- `lib/src/models/app_settings.dart`: `WeightUnit`（`g/kg` ⇄ `lb/oz`）・既定制限・ハプティクス・Pro 状態

### サービス・状態管理
- `lib/src/services/csv_service.dart`: UTF-8 BOM 付き RFC 4180 CSV 生成・共有書き出し
- `lib/src/services/affiliate_service.dart`: じゃらん（ValueCommerce ラップ対応）・Amazon キーワード検索 URL 生成（`--dart-define` 設定対応・固定価格/画像キャッシュなし）
- `lib/src/services/pro_controller.dart`: StoreKit 非消耗型課金（`in_app_purchase`）・購入復元・永続化コントローラー
- `lib/src/services/template_service.dart` / `lib/src/services/settings_service.dart` / `lib/src/services/haptic_service.dart`
- `lib/src/providers/trip_provider.dart`: 集計拡張 `TripMetrics`、`updateItemCount`、`updateWeightLimit`、`createTripFromTemplate`、`帰省`/`涼しい`/`出張` の自動生成ルール追加
- `lib/src/providers/template_provider.dart` / `lib/src/providers/settings_provider.dart`

### 画面・コンポーネント
- `lib/main.dart`: `MultiProvider`・`AppTheme.lightTheme`・`MainShellScreen`
- `lib/src/screens/main_shell_screen.dart`
- `lib/src/screens/trip_list_screen.dart` + `lib/src/widgets/boarding_pass_hero_card.dart`
- `lib/src/screens/trip_detail_screen.dart` + `lib/src/widgets/progress_ring.dart` + `lib/src/widgets/weight_gauge_bar.dart`
- `lib/src/screens/create_trip_screen.dart` + `lib/src/widgets/weight_limit_sheet.dart`
- `lib/src/screens/templates_screen.dart`
- `lib/src/screens/settings_screen.dart` + `lib/src/widgets/pro_upgrade_card.dart`
- `lib/src/widgets/add_item_sheet.dart`
- `lib/src/widgets/affiliate_pr_cards.dart`
- `ios/Runner/Info.plist`: 表示名を `PackWise` へ変更、`LSApplicationQueriesSchemes` 追加
- `ios/Runner.xcodeproj/project.pbxproj` / `ios/ExportOptions.plist` / `ios/fastlane/Appfile`: Bundle ID を `com.hikuzawa.packwise`、プロファイル名を `PackWise App Store` へ統一
- `pubspec.yaml`: 未使用のテンプレート依存（`google_mobile_ads`, `firebase_core`, `firebase_analytics`, `vibration`）を削除し、`GADApplicationIdentifier` 未設定による起動クラッシュを防止
- `tool/fetch_profile.py` / `.github/workflows/release_ios.yml` / `.github/workflows/build_and_release.yml`: `kenketsu-log` 互換の TestFlight 手動配布ワークフロー（ASC API でプロビジョニングプロファイル自動取得）と `lint_and_test` 専用 CI に整理

---

## 3. テスト・検証
- `test/trip_provider_test.dart`: 既存テストを維持
- `test/csv_service_test.dart`: CSV BOM・RFC 4180 エスケープ・空アイテム旅行テスト
- `test/redesign_logic_test.dart`: スターターテンプレート重量・個数ステッパー・単位変換・PR URL 生成テスト
- `test/widget_redesign_test.dart`: 3タブ遷移・CSV表記（JSONなし）・Pro切替でPR非表示・未完了フィルタ・1タップ重量プリセット・旅行作成遷移テスト

GitHub Actions（`build_and_release.yml` の `lint_and_test` ジョブ）で `flutter pub get` / `flutter analyze` / `flutter test` を検証します。
