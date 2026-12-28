import 'package:flutter/material.dart';

import '../data/presets.dart';
import '../theme/app_theme.dart';

/// 重量制限をプリセットまたは任意グラム入力で変更するボトムシート。
Future<int?> showWeightLimitSheet(
  BuildContext context, {
  required int initialGrams,
  String title = '重量制限を変更',
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _WeightLimitSheet(
      initialGrams: initialGrams,
      title: title,
    ),
  );
}

class _WeightLimitSheet extends StatefulWidget {
  final int initialGrams;
  final String title;

  const _WeightLimitSheet({
    required this.initialGrams,
    required this.title,
  });

  @override
  State<_WeightLimitSheet> createState() => _WeightLimitSheetState();
}

class _WeightLimitSheetState extends State<_WeightLimitSheet> {
  late int _selectedGrams;
  late TextEditingController _customController;

  @override
  void initState() {
    super.initState();
    _selectedGrams = widget.initialGrams;
    _customController = TextEditingController(
      text: widget.initialGrams > 0 ? widget.initialGrams.toString() : '',
    );
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _selectPreset(int grams) {
    setState(() {
      _selectedGrams = grams;
      _customController.text = grams > 0 ? grams.toString() : '';
    });
  }

  void _apply() {
    final raw = _customController.text.trim();
    if (raw.isEmpty) {
      Navigator.of(context).pop(0);
      return;
    }
    final parsed = int.tryParse(raw);
    if (parsed == null || parsed < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('0以上の整数（グラム）を入力してください')),
      );
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.cardBorder,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'キャンセル',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              Expanded(
                child: Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: _apply,
                child: const Text('決定'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.1,
            children: kWeightLimitPresets.map((preset) {
              final selected = _selectedGrams == preset.grams;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _selectPreset(preset.grams),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.oceanBlueSoft : AppColors.warmSand,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? AppColors.oceanBlue : AppColors.cardBorder,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Text(
                            preset.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.oceanBlue
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          if (selected)
                            const Icon(
                              Icons.check_circle,
                              size: 16,
                              color: AppColors.oceanBlue,
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        preset.displayWeight,
                        style: tabularStyle(
                          const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _customController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: '詳細入力（グラム）',
              hintText: '空欄で制限なし（例: 7000）',
              suffixText: 'g',
            ),
            onChanged: (value) {
              final parsed = int.tryParse(value.trim());
              setState(() {
                _selectedGrams = parsed ?? 0;
              });
            },
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _apply,
            child: const Text('この制限を適用'),
          ),
        ],
      ),
    );
  }
}
