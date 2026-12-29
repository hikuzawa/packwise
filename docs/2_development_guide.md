# 開発ガイドライン・環境構築手順

本ドキュメントは、プロジェクトに参加する開発者（またはAI）が開発ルールを理解し、一貫したコードを記述し、AdMobやFirebaseを正しくセットアップするためのガイドです。

---

## 1. ディレクトリ構造
プロジェクトは以下のクリーンアーキテクチャに配慮したディレクトリ構造を推奨します。

```text
flutter_template_project/
├── .github/workflows/      # CI/CD (GitHub Actions) 設定
├── android/
│   └── fastlane/           # Android用自動ビルド・リリース設定
├── ios/
│   └── fastlane/           # iOS用自動ビルド・リリース設定
├── docs/                   # プロジェクト管理・設計ドキュメント
├── lib/
│   ├── main.dart           # アプリのエントリーポイント
│   └── src/
│       ├── ad/             # AdMob広告関連コード (ad_manager.dart)
│       ├── analytics/      # Analytics関連コード (analytics_manager.dart)
│       ├── ui/             # 各画面のWidget (screens/widgets)
│       └── common/         # 共通ユーティリティ、定数、テーマ
└── pubspec.yaml            # パッケージ依存関係管理
```

---

## 2. 外部連携の環境設定手順

本番ビルドを行うには、Google AdMobとFirebaseの設定ファイルを各OSのプロジェクト内に配置する必要があります。

### 2.1. Google AdMob の設定

#### Androidの設定
1. `android/app/src/main/AndroidManifest.xml` を開きます。
2. `<application>` タグ内に以下のメタデータを追加し、`[YOUR_ADMOB_APP_ID]` を AdMobコンソールで発行された **アプリID** に置き換えます（テスト時はデフォルトで設定されているダミーIDで動作します）。
```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-3940256099942544~3347511713"/> <!-- テスト用ID -->
```

#### iOSの設定
1. `ios/Runner/Info.plist` を開きます。
2. 以下のキーと文字列を追加し、同様にアプリIDを指定します。
```xml
<key>GADApplicationIdentifier</key>
<string>ca-app-pub-3940256099942544~1458002511</string> <!-- テスト用ID -->
<key>SKAdNetworkItems</key>
<array>
  <dict>
    <key>SKAdNetworkIdentifier</key>
    <string>cstr6suwn9.skadnetwork</string>
  </dict>
</array>
```

### 2.2. Firebase (Analytics) の設定
Firebase Analyticsを動作させるには、Firebaseコンソールでプロジェクトを作成し、各設定ファイルを配置します。

*   **Android**: Firebaseコンソールから `google-services.json` をダウンロードし、`android/app/` ディレクトリ直下に配置します。
*   **iOS**: Firebaseコンソールから `GoogleService-Info.plist` をダウンロードし、Xcodeを使用して `ios/Runner/` ディレクトリ直下に配置（プロジェクトに追加）します。

---

## 3. コード品質管理（Linter）
コードの一貫性を維持するため、静的解析ツールを有効にしています。

*   **解析実行コマンド**:
    ```bash
    flutter analyze
    ```
*   コードをコミットまたはプッシュする前に、必ずこのコマンドを実行してエラーやワーニングがないことを確認してください（GitHub Actionsでも自動実行されます）。
*   警告のルールを変更したい場合は、ルートディレクトリの `analysis_options.yaml` を編集します。
