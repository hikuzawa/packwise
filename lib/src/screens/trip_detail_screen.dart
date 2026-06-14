import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/trip_provider.dart';
import '../models/packing_item.dart';

/// 旅行の持ち物リスト（パッキングリスト）を表示・編集する詳細画面。
class TripDetailScreen extends StatefulWidget {
  final String tripId;

  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  // カテゴリ一覧
  final List<String> _categories = ['必須', '衣類', '洗面用具', 'ガジェット', 'ビジネス', 'その他'];

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy/MM/dd');

    return Scaffold(
      appBar: AppBar(
        title: const Text('パッキングリスト'),
      ),
      body: Consumer<TripProvider>(
        builder: (context, provider, child) {
          // 指定された旅行を取得
          final tripIndex = provider.trips.indexWhere((t) => t.id == widget.tripId);
          if (tripIndex == -1) {
            return const Center(
              child: Text('該当する旅行データが見つかりません'),
            );
          }

          final trip = provider.trips[tripIndex];

          // 各種統計データの計算
          int totalCount = 0;
          int packedCount = 0;
          int totalWeight = 0;

          // カテゴリごとにアイテムを分類
          final Map<String, List<PackingItem>> categorizedItems = {
            for (var cat in _categories) cat: [],
          };

          for (var item in trip.items) {
            totalCount += item.count;
            totalWeight += item.count * item.weightGrams;
            if (item.isPacked) {
              packedCount += item.count;
            }

            // カテゴリの分類（定義外のものは「その他」へ）
            if (categorizedItems.containsKey(item.category)) {
              categorizedItems[item.category]!.add(item);
            } else {
              categorizedItems['その他']!.add(item);
            }
          }

          final progress = totalCount == 0 ? 0.0 : packedCount / totalCount;
          final progressPercent = (progress * 100).toInt();
          final isOverWeight = trip.weightLimitGrams > 0 && totalWeight > trip.weightLimitGrams;

          return Column(
            children: [
              // 旅行のサマリー情報カード
              Card(
                margin: const EdgeInsets.all(12),
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '日程: ${dateFormat.format(trip.departureDate)} (${trip.durationDays}日間) | ${trip.purpose} | ${trip.climate}の気候',
                        style: TextStyle(fontSize: 13, color: Colors.blueGrey[600]),
                      ),
                      const SizedBox(height: 12),
                      
                      // 進捗バー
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
                            '$packedCount / $totalCount 個 ($progressPercent%)',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 重量制限表示
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '現在の総重量: ${(totalWeight / 1000).toStringAsFixed(2)} kg',
                            style: TextStyle(
                              fontSize: 14,
                              color: isOverWeight ? Colors.red : Colors.blueGrey[800],
                              fontWeight: isOverWeight ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          if (trip.weightLimitGrams > 0)
                            Text(
                              '制限: ${(trip.weightLimitGrams / 1000).toStringAsFixed(1)} kg',
                              style: TextStyle(
                                fontSize: 14,
                                color: isOverWeight ? Colors.red : Colors.grey,
                                fontWeight: isOverWeight ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                        ],
                      ),
                      if (isOverWeight)
                        Padding(
                          padding: const EdgeInsets.only(top: 6.0),
                          child: Text(
                            '⚠️ 制限重量を ${( (totalWeight - trip.weightLimitGrams) / 1000).toStringAsFixed(2)} kg 超過しています！',
                            style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // 持ち物リスト
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: _categories.map((category) {
                    final items = categorizedItems[category] ?? [];
                    if (items.isEmpty) return const SizedBox.shrink();

                    return ExpansionTile(
                      initiallyExpanded: true,
                      title: Text(
                        '$category (${items.length})',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      children: items.map((item) {
                        return Dismissible(
                          key: Key(item.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20.0),
                            color: Colors.redAccent,
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (direction) {
                            provider.deleteItem(trip.id, item.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('「${item.name}」を削除しました')),
                            );
                          },
                          child: ListTile(
                            leading: Checkbox(
                              value: item.isPacked,
                              onChanged: (value) {
                                provider.toggleItemPacked(trip.id, item.id);
                              },
                            ),
                            title: Text(
                              item.name,
                              style: TextStyle(
                                decoration: item.isPacked ? TextDecoration.lineThrough : null,
                                color: item.isPacked ? Colors.grey : null,
                              ),
                            ),
                            subtitle: Text('${item.weightGrams}g × ${item.count}個'),
                            trailing: IconButton(
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () {
                                _showItemDialog(context, provider, trip.id, item: item);
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final provider = context.read<TripProvider>();
          _showItemDialog(context, provider, widget.tripId);
        },
        tooltip: '持ち物を追加',
        child: const Icon(Icons.add),
      ),
    );
  }

  // 持ち物追加・編集ダイアログ
  void _showItemDialog(BuildContext context, TripProvider provider, String tripId, {PackingItem? item}) {
    final isEdit = item != null;
    final formKey = GlobalKey<FormState>();

    String name = item?.name ?? '';
    String category = item?.category ?? '必須';
    int weightGrams = item?.weightGrams ?? 0;
    int count = item?.count ?? 1;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEdit ? '持ち物の編集' : '持ち物の追加'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 名前
                  TextFormField(
                    initialValue: name,
                    decoration: const InputDecoration(labelText: 'アイテム名'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'アイテム名を入力してください';
                      }
                      return null;
                    },
                    onSaved: (value) => name = value ?? '',
                  ),
                  const SizedBox(height: 12),

                  // カテゴリ
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'カテゴリ'),
                    items: _categories.map((c) {
                      return DropdownMenuItem(value: c, child: Text(c));
                    }).toList(),
                    onChanged: (value) {
                      category = value!;
                    },
                  ),
                  const SizedBox(height: 12),

                  // 個数
                  TextFormField(
                    initialValue: count.toString(),
                    decoration: const InputDecoration(labelText: '個数'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) return '個数を入力してください';
                      final val = int.tryParse(value);
                      if (val == null || val <= 0) return '1以上の数値を入力してください';
                      return null;
                    },
                    onSaved: (value) => count = int.parse(value!),
                  ),
                  const SizedBox(height: 12),

                  // 重さ（グラム）
                  TextFormField(
                    initialValue: weightGrams.toString(),
                    decoration: const InputDecoration(labelText: '重さ (グラム/個)'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) return '重さを入力してください';
                      final val = int.tryParse(value);
                      if (val == null || val < 0) return '0以上の数値を入力してください';
                      return null;
                    },
                    onSaved: (value) => weightGrams = int.parse(value!),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('キャンセル'),
            ),
            TextButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  formKey.currentState!.save();

                  if (isEdit) {
                    final updatedItem = item.copyWith(
                      name: name,
                      category: category,
                      weightGrams: weightGrams,
                      count: count,
                    );
                    provider.updateItem(tripId, updatedItem);
                  } else {
                    final newItem = PackingItem(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: name,
                      category: category,
                      weightGrams: weightGrams,
                      count: count,
                      isPacked: false,
                    );
                    provider.addItem(tripId, newItem);
                  }

                  Navigator.of(context).pop();
                }
              },
              child: Text(isEdit ? '更新' : '追加'),
            ),
          ],
        );
      },
    );
  }
}
