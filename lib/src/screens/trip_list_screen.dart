import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/trip_provider.dart';
import '../models/trip.dart';
import 'create_trip_screen.dart';
import 'trip_detail_screen.dart';

/// 登録されている旅行の一覧を表示する画面。
class TripListScreen extends StatelessWidget {
  const TripListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy/MM/dd');

    return Scaffold(
      appBar: AppBar(
        title: const Text('PackWise - 旅行一覧'),
      ),
      body: Consumer<TripProvider>(
        builder: (context, provider, child) {
          final trips = provider.trips;

          if (trips.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.luggage, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    '登録されている旅行がありません',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '右下のボタンから新しい旅行を追加しましょう！',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const CreateTripScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('旅行を追加する'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: trips.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final trip = trips[index];
              
              // パッキング進捗の集計 (個数ベース)
              int totalCount = 0;
              int packedCount = 0;
              int totalWeight = 0;
              for (var item in trip.items) {
                totalCount += item.count;
                if (item.isPacked) {
                  packedCount += item.count;
                }
                totalWeight += item.count * item.weightGrams;
              }

              final progress = totalCount == 0 ? 0.0 : packedCount / totalCount;
              final progressPercent = (progress * 100).toInt();

              // 重量制限オーバーチェック
              final isOverWeight = trip.weightLimitGrams > 0 && totalWeight > trip.weightLimitGrams;

              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => TripDetailScreen(tripId: trip.id),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                trip.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // 目的や気候のタグ表示
                            Row(
                              children: [
                                Chip(
                                  label: Text(trip.purpose, style: const TextStyle(fontSize: 12)),
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                const SizedBox(width: 4),
                                Chip(
                                  label: Text(trip.climate, style: const TextStyle(fontSize: 12)),
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '出発日: ${dateFormat.format(trip.departureDate)} (${trip.durationDays}日間)',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        // パッキング進捗バー
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 8,
                                  backgroundColor: Colors.grey[200],
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    progressPercent == 100 ? Colors.green : Colors.blue,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '$progressPercent%',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // 重量表示
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '総重量: ${(totalWeight / 1000).toStringAsFixed(2)} kg',
                              style: TextStyle(
                                fontSize: 14,
                                color: isOverWeight ? Colors.red : Colors.grey[700],
                                fontWeight: isOverWeight ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                            if (trip.weightLimitGrams > 0)
                              Text(
                                '制限: ${(trip.weightLimitGrams / 1000).toStringAsFixed(1)} kg',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                          ],
                        ),
                        
                        // 削除ボタン
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () {
                                _confirmDelete(context, provider, trip);
                              },
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const CreateTripScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, TripProvider provider, Trip trip) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('旅行の削除'),
          content: Text('「${trip.name}」を削除してもよろしいですか？\nこの操作は取り消せません。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('キャンセル'),
            ),
            TextButton(
              onPressed: () {
                provider.deleteTrip(trip.id);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('「${trip.name}」を削除しました')),
                );
              },
              child: const Text('削除', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
