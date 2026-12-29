import 'dart:io';
import 'dart:ui' show Rect;

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../l10n/app_l10n.dart';
import '../models/trip.dart';

/// 旅行・持ち物データの CSV バックアップ生成および共有サービス。
abstract final class CsvService {
  static const List<String> headers = [
    '旅行ID',
    '旅行名',
    '出発日',
    '日数',
    '目的',
    '気候',
    '制限重量(g)',
    '品名',
    'カテゴリ',
    '単体重量(g)',
    '個数',
    '合計重量(g)',
    'パッキング済',
  ];

  static const List<String> headersEn = [
    'Trip ID',
    'Trip Name',
    'Departure Date',
    'Days',
    'Purpose',
    'Climate',
    'Weight Limit (g)',
    'Item Name',
    'Category',
    'Unit Weight (g)',
    'Quantity',
    'Subtotal Weight (g)',
    'Packed',
  ];

  /// RFC 4180 準拠・UTF-8 BOM 付きの CSV 文字列を生成する（Excel 文字化け対策）。
  static String buildTripsCsv(List<Trip> trips, {AppL10n? l10n}) {
    final isEnglish = l10n?.isEnglish ?? false;
    final activeHeaders = isEnglish ? headersEn : headers;
    final dateFormat = DateFormat('yyyy-MM-dd');
    final buffer = StringBuffer('\uFEFF');
    buffer.writeln(activeHeaders.map(escapeCell).join(','));

    for (final trip in trips) {
      final dateStr = dateFormat.format(trip.departureDate);
      final purposeStr =
          isEnglish ? l10n!.purposeLabel(trip.purpose) : trip.purpose;
      final climateStr =
          isEnglish ? l10n!.climateLabel(trip.climate) : trip.climate;

      if (trip.items.isEmpty) {
        final row = [
          trip.id,
          trip.name,
          dateStr,
          trip.durationDays.toString(),
          purposeStr,
          climateStr,
          trip.weightLimitGrams.toString(),
          '',
          '',
          '0',
          '0',
          '0',
          '0',
        ];
        buffer.writeln(row.map(escapeCell).join(','));
        continue;
      }

      for (final item in trip.items) {
        final subtotal = item.weightGrams * item.count;
        final categoryStr =
            isEnglish ? l10n!.categoryLabel(item.category) : item.category;
        final row = [
          trip.id,
          trip.name,
          dateStr,
          trip.durationDays.toString(),
          purposeStr,
          climateStr,
          trip.weightLimitGrams.toString(),
          item.name,
          categoryStr,
          item.weightGrams.toString(),
          item.count.toString(),
          subtotal.toString(),
          item.isPacked ? '1' : '0',
        ];
        buffer.writeln(row.map(escapeCell).join(','));
      }
    }

    return buffer.toString();
  }

  /// CSV セルを RFC 4180 準拠でエスケープする。
  static String escapeCell(String raw) {
    final needsQuotes = raw.contains(',') ||
        raw.contains('"') ||
        raw.contains('\n') ||
        raw.contains('\r');
    if (!needsQuotes) return raw;
    final escaped = raw.replaceAll('"', '""');
    return '"$escaped"';
  }

  /// 一時ディレクトリへ CSV を書き出し、iOS 共有シートを開く。
  static Future<File> exportAndShareCsv(
    List<Trip> trips, {
    String filePrefix = 'packwise_backup',
    AppL10n? l10n,
    Rect? sharePositionOrigin,
  }) async {
    final dir = await getTemporaryDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final file = File('${dir.path}/${filePrefix}_$timestamp.csv');
    final csv = buildTripsCsv(trips, l10n: l10n);
    await file.writeAsString(csv, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: l10n?.csvShareSubject ?? 'PackWise CSVバックアップ',
        sharePositionOrigin: sharePositionOrigin,
      ),
    );
    return file;
  }
}
