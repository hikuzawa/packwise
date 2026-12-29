import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/trip.dart';

/// じゃらん／Amazon 等のネイティブ PR 連携サービス。
///
/// 規約上の配慮：
/// - Amazon は固定価格・商品画像を保持せず、キーワード検索リンク + 自前アイコンのみ使用する。
/// - 実世界サービス（旅行予約）と物理商品（トラベルギア）は App Store 3.1.3(e) 対象外で外部起動可。
/// - UI では必ず明瞭な「PR」バッジを表示する。
/// - アフィリエイト識別子は `--dart-define` で注入し、ソースコードに直書きしない。
class TravelPartnerCardData {
  final String partnerLabel;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final IconData icon;
  final bool isJalan;
  final Uri url;

  const TravelPartnerCardData({
    required this.partnerLabel,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.icon,
    required this.isJalan,
    required this.url,
  });
}

class GearRecommendationData {
  final String title;
  final String meta;
  final IconData icon;
  final Uri url;

  const GearRecommendationData({
    required this.title,
    required this.meta,
    required this.icon,
    required this.url,
  });
}

abstract final class AffiliateService {
  /// `--dart-define=AMAZON_ASSOCIATE_TAG=...` で注入する Amazon アソシエイトタグ（JP）。
  static const String amazonAssociateTag = String.fromEnvironment(
    'AMAZON_ASSOCIATE_TAG',
    defaultValue: '',
  );

  /// `--dart-define=AMAZON_US_ASSOCIATE_TAG=...` で注入する Amazon アソシエイトタグ（US/Global）。
  static const String amazonUsAssociateTag = String.fromEnvironment(
    'AMAZON_US_ASSOCIATE_TAG',
    defaultValue: '',
  );

  /// `--dart-define=JALAN_VC_SID=...` / `JALAN_VC_PID=...` で注入するバリューコマース設定。
  static const String jalanVcSid = String.fromEnvironment(
    'JALAN_VC_SID',
    defaultValue: '',
  );
  static const String jalanVcPid = String.fromEnvironment(
    'JALAN_VC_PID',
    defaultValue: '',
  );

  static Uri buildAmazonSearchUri(
    String keyword, {
    String? tagOverride,
    bool isEnglish = false,
  }) {
    final defaultTag = isEnglish ? amazonUsAssociateTag : amazonAssociateTag;
    final tag = (tagOverride ?? defaultTag).trim();
    final params = <String, String>{
      'k': keyword,
      if (tag.isNotEmpty) 'tag': tag,
    };
    final host = isEnglish ? 'www.amazon.com' : 'www.amazon.co.jp';
    return Uri.https(host, '/s', params);
  }

  static Uri buildJalanSearchUri(
    String keyword, {
    String? vcSidOverride,
    String? vcPidOverride,
  }) {
    final cleanKeyword = keyword.trim().isEmpty ? '国内旅行' : keyword.trim();
    final targetUrl = Uri.https('www.jalan.net', '/uw/uwp2011/uww2011init.do', {
      'keyword': cleanKeyword,
    });
    final sid = (vcSidOverride ?? jalanVcSid).trim();
    final pid = (vcPidOverride ?? jalanVcPid).trim();
    if (sid.isNotEmpty && pid.isNotEmpty) {
      return Uri.https('ck.jp.ap.valuecommerce.com', '/servlet/referral', {
        'sid': sid,
        'pid': pid,
        'vc_url': targetUrl.toString(),
      });
    }
    return targetUrl;
  }

  /// ホーム画面「〇〇の旅サポート (PR)」のカード群を生成する。
  /// 英語モードでは日本限定のじゃらんリンクを出さず、Amazon.com の英語トラベルギア検索カードのみ返す。
  static List<TravelPartnerCardData> buildHomePartnerCards(
    Trip? nextTrip, {
    bool isEnglish = false,
  }) {
    if (isEnglish) {
      return [
        TravelPartnerCardData(
          partnerLabel: 'Amazon',
          title: 'LCC 7 kg Packing Gear',
          subtitle: 'Compression cubes & luggage scales',
          ctaLabel: 'View on Amazon ↗',
          icon: Icons.luggage_outlined,
          isJalan: false,
          url: buildAmazonSearchUri(
            'ultralight compression packing cubes digital luggage scale',
            isEnglish: true,
          ),
        ),
        TravelPartnerCardData(
          partnerLabel: 'Amazon',
          title: 'Carry-On Tech Essentials',
          subtitle: 'Compact GaN chargers & travel adapters',
          ctaLabel: 'View on Amazon ↗',
          icon: Icons.power_outlined,
          isJalan: false,
          url: buildAmazonSearchUri(
            'compact GaN travel charger universal adapter pouch',
            isEnglish: true,
          ),
        ),
      ];
    }

    final destination = _extractDestinationLabel(nextTrip?.name);
    final jalanTitle = destination != null
        ? '$destinationのホテル・レンタカー予約'
        : '旅先のホテル・レンタカー予約';
    final jalanQuery = destination ?? '人気観光地 ホテル';

    return [
      TravelPartnerCardData(
        partnerLabel: 'じゃらん',
        title: jalanTitle,
        subtitle: '直前割・現地体験をチェック',
        ctaLabel: 'じゃらんで探す ↗',
        icon: Icons.hotel_outlined,
        isJalan: true,
        url: buildJalanSearchUri(jalanQuery),
      ),
      TravelPartnerCardData(
        partnerLabel: 'Amazon',
        title: 'LCC 7kg対策ギア',
        subtitle: '圧縮ポーチ・吊り下げ秤',
        ctaLabel: 'Amazonで見る ↗',
        icon: Icons.luggage_outlined,
        isJalan: false,
        url: buildAmazonSearchUri('LCC 旅行 軽量化 圧縮袋 吊り下げ秤'),
      ),
    ];
  }

  /// パッキング詳細画面の文脈連動 Amazon ギア提案（3件）を生成する。
  static List<GearRecommendationData> buildDetailGearRecommendations(
    Trip trip, {
    required bool isOverWeight,
    bool isEnglish = false,
  }) {
    if (isEnglish) {
      if (isOverWeight) {
        return [
          GearRecommendationData(
            title: 'Digital Luggage Scale',
            meta: '90g pocket scale · weigh ahead',
            icon: Icons.scale_outlined,
            url: buildAmazonSearchUri(
              'digital luggage scale hanging travel lightweight',
              isEnglish: true,
            ),
          ),
          GearRecommendationData(
            title: 'Compression Cubes',
            meta: 'Pack bulky clothes tighter',
            icon: Icons.compress_outlined,
            url: buildAmazonSearchUri(
              'ultralight compression packing cubes travel',
              isEnglish: true,
            ),
          ),
          GearRecommendationData(
            title: 'Slim Power Bank',
            meta: '10,000mAh · ultralight',
            icon: Icons.battery_charging_full_outlined,
            url: buildAmazonSearchUri(
              'ultralight 10000mAh portable charger slim',
              isEnglish: true,
            ),
          ),
        ];
      }

      if (trip.climate == '雨') {
        return [
          GearRecommendationData(
            title: 'Ultralight Umbrella',
            meta: 'Compact & windproof',
            icon: Icons.umbrella_outlined,
            url: buildAmazonSearchUri(
              'ultralight compact travel umbrella windproof',
              isEnglish: true,
            ),
          ),
          GearRecommendationData(
            title: 'Waterproof Bag Cover',
            meta: 'Keep backpacks dry in rain',
            icon: Icons.water_drop_outlined,
            url: buildAmazonSearchUri(
              'waterproof backpack rain cover lightweight',
              isEnglish: true,
            ),
          ),
          GearRecommendationData(
            title: 'Quick-Dry Towel',
            meta: 'Microfiber · travel size',
            icon: Icons.dry_cleaning_outlined,
            url: buildAmazonSearchUri(
              'quick dry microfiber travel towel compact',
              isEnglish: true,
            ),
          ),
        ];
      }

      if (trip.climate == '寒い') {
        return [
          GearRecommendationData(
            title: 'Compression Cubes',
            meta: 'Shrink bulky winter layers',
            icon: Icons.compress_outlined,
            url: buildAmazonSearchUri(
              'compression packing cubes winter clothes travel',
              isEnglish: true,
            ),
          ),
          GearRecommendationData(
            title: 'Digital Luggage Scale',
            meta: '90g pocket scale · weigh ahead',
            icon: Icons.scale_outlined,
            url: buildAmazonSearchUri(
              'digital luggage scale hanging travel lightweight',
              isEnglish: true,
            ),
          ),
          GearRecommendationData(
            title: 'Packable Neck Gaiter',
            meta: 'Warm, thin & lightweight',
            icon: Icons.ac_unit,
            url: buildAmazonSearchUri(
              'merino wool neck gaiter lightweight winter travel',
              isEnglish: true,
            ),
          ),
        ];
      }

      return [
        GearRecommendationData(
          title: 'Digital Luggage Scale',
          meta: '90g pocket scale · weigh ahead',
          icon: Icons.scale_outlined,
          url: buildAmazonSearchUri(
            'digital luggage scale hanging travel lightweight',
            isEnglish: true,
          ),
        ),
        GearRecommendationData(
          title: 'Compression Cubes',
          meta: 'Space-saving organization',
          icon: Icons.compress_outlined,
          url: buildAmazonSearchUri(
            'ultralight compression packing cubes travel',
            isEnglish: true,
          ),
        ),
        GearRecommendationData(
          title: 'Compact GaN Charger',
          meta: 'Fast USB-C PD · pocket size',
          icon: Icons.power_outlined,
          url: buildAmazonSearchUri(
            'compact USB-C GaN travel charger',
            isEnglish: true,
          ),
        ),
      ];
    }

    if (isOverWeight) {
      return [
        GearRecommendationData(
          title: 'デジタル吊り下げ秤',
          meta: '本体90g・事前計量',
          icon: Icons.scale_outlined,
          url: buildAmazonSearchUri('デジタル ラゲッジスケール 吊り下げ秤'),
        ),
        GearRecommendationData(
          title: '衣類圧縮ポーチ',
          meta: 'かさばる衣類を圧縮',
          icon: Icons.compress_outlined,
          url: buildAmazonSearchUri('旅行 衣類圧縮ポーチ 軽量'),
        ),
        GearRecommendationData(
          title: '超軽量バッテリー',
          meta: '10000mAh・軽量モデル',
          icon: Icons.battery_charging_full_outlined,
          url: buildAmazonSearchUri('モバイルバッテリー 軽量 10000mAh'),
        ),
      ];
    }

    if (trip.climate == '雨') {
      return [
        GearRecommendationData(
          title: '超軽量折りたたみ傘',
          meta: '晴雨兼用・携帯用',
          icon: Icons.umbrella_outlined,
          url: buildAmazonSearchUri('折りたたみ傘 超軽量 晴雨兼用'),
        ),
        GearRecommendationData(
          title: '防水バッグカバー',
          meta: 'リュック・荷物の雨対策',
          icon: Icons.water_drop_outlined,
          url: buildAmazonSearchUri('ザックカバー 防水 軽量'),
        ),
        GearRecommendationData(
          title: '速乾トラベルタオル',
          meta: 'コンパクト・軽量',
          icon: Icons.dry_cleaning_outlined,
          url: buildAmazonSearchUri('速乾タオル 旅行 コンパクト'),
        ),
      ];
    }

    if (trip.climate == '寒い') {
      return [
        GearRecommendationData(
          title: '衣類圧縮ポーチ',
          meta: '冬服の体積をスッキリ',
          icon: Icons.compress_outlined,
          url: buildAmazonSearchUri('旅行 衣類圧縮ポーチ 冬服'),
        ),
        GearRecommendationData(
          title: 'デジタル吊り下げ秤',
          meta: '本体90g・事前計量',
          icon: Icons.scale_outlined,
          url: buildAmazonSearchUri('デジタル ラゲッジスケール 吊り下げ秤'),
        ),
        GearRecommendationData(
          title: '防寒ネックウォーマー',
          meta: '薄手・軽量コンパクト',
          icon: Icons.ac_unit,
          url: buildAmazonSearchUri('ネックウォーマー 軽量 防寒'),
        ),
      ];
    }

    return [
      GearRecommendationData(
        title: 'デジタル吊り下げ秤',
        meta: '本体90g・事前計量',
        icon: Icons.scale_outlined,
        url: buildAmazonSearchUri('デジタル ラゲッジスケール 吊り下げ秤'),
      ),
      GearRecommendationData(
        title: '衣類圧縮ポーチ',
        meta: '省スペース収納に',
        icon: Icons.compress_outlined,
        url: buildAmazonSearchUri('旅行 衣類圧縮ポーチ 軽量'),
      ),
      GearRecommendationData(
        title: '急速PD充電器',
        meta: '小型GaN・ケーブル一体',
        icon: Icons.power_outlined,
        url: buildAmazonSearchUri('USB-C 充電器 GaN 小型 旅行'),
      ),
    ];
  }

  /// 詳細画面下部向けの1行じゃらん導線を生成する（日本語モード専用）。
  static TravelPartnerCardData buildDetailJalanCard(Trip trip) {
    final destination = _extractDestinationLabel(trip.name) ?? trip.name;
    return TravelPartnerCardData(
      partnerLabel: 'じゃらん',
      title: '$destinationの宿・アクセス',
      subtitle: '',
      ctaLabel: '探す ↗',
      icon: Icons.hotel_outlined,
      isJalan: true,
      url: buildJalanSearchUri(destination),
    );
  }

  static String? _extractDestinationLabel(String? tripName) {
    if (tripName == null || tripName.trim().isEmpty) return null;
    final trimmed = tripName.trim();
    final parts = trimmed.split(RegExp(r'\s+'));
    final first = parts.first;
    return first.isEmpty ? trimmed : first;
  }

  /// 外部ブラウザで PR リンクを開く。
  static Future<bool> openExternalPrUrl(Uri url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
