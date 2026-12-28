import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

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

  /// RFC 4180 準拠・UTF-8 BOM 付きの CSV 文字列を生成する（Excel 文字化け対策）。
  static String buildTripsCsv(List<Trip> trips) {
    final dateFormat = DateFormat('yyyy-MM-dd');
    final buffer = StringBuffer('\uFEFF');
    buffer.writeln(headers.map(escapeCell).join(','));

    for (final trip in trips) {
      final dateStr = dateFormat.format(trip.departureDate);
      if (trip.items.isEmpty) {
        final row = [
          trip.id,
          trip.name,
          dateStr,
          trip.durationDays.toString(),
          trip.purpose,
          trip.climate,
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
        final row = [
          trip.id,
          trip.name,
          dateStr,
          trip.durationDays.toString(),
          trip.purpose,
          trip.climate,
          trip.weightLimitGrams.toString(),
          item.name,
          item.category,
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
    final needsQuotes =
        raw.contains(',') || raw.contains('"') || raw.contains('\n') || raw.contains('\r');
    if (!needsQuotes) return raw;
    final escaped = raw.replaceAll('"', '""');
    return '"$escaped"';
  }

  /// 一時ディレクトリへ CSV を書き出し、iOS 共有シートを開く。
  static Future<File> exportAndShareCsv(
    List<Trip> trips, {
    String filePrefix = 'packwise_backup',
  }) async {
    final dir = await getTemporaryDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final file = File('${dir.path}/${filePrefix}_$timestamp.csv');
    final csv = buildTripsCsv(trips);
    await file.writeAsString(csv, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: 'PackWise CSVバックアップ',
      ),
    );
    return file;
  }
}
