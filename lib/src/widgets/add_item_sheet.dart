import 'package:flutter/material.dart';

import '../data/presets.dart';
import '../l10n/app_l10n.dart';
import '../models/app_settings.dart';
import '../models/packing_item.dart';
import '../theme/app_theme.dart';

/// アイテム追加・編集モーダルボトムシート（画面4準拠）。
Future<PackingItem?> showAddItemSheet(
  BuildContext context, {
  required int currentTotalGrams,
  required int weightLimitGrams,
  required AppSettings settings,
  PackingItem? existingItem,
}) {
  return showModalBottomSheet<PackingItem>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => AddItemSheet(
      currentTotalGrams: currentTotalGrams,
      weightLimitGrams: weightLimitGrams,
      settings: settings,
      existingItem: existingItem,
    ),
  );
}

class AddItemSheet extends StatefulWidget {
  final int currentTotalGrams;
  final int weightLimitGrams;
  final AppSettings settings;
  final PackingItem? existingItem;

  const AddItemSheet({
    super.key,
    required this.currentTotalGrams,
    required this.weightLimitGrams,
    required this.settings,
    this.existingItem,
  });

  @override
  State<AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<AddItemSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _weightController;
  late String _category;
  late int _count;
  String? _selectedPresetName;

  bool get _isEdit => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _nameController = TextEditingController(text: item?.name ?? '');
    _weightController = TextEditingController(
      text: item != null ? item.weightGrams.toString() : '',
    );
    _category = item?.category ?? '必須';
    _count = item?.count ?? 1;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  int get _unitWeightGrams => int.tryParse(_weightController.text.trim()) ?? 0;

  int get _itemSubtotalGrams => _unitWeightGrams * _count;

  int get _projectedTotalGrams {
    final oldSubtotal = widget.existingItem != null
        ? widget.existingItem!.weightGrams * widget.existingItem!.count
        : 0;
    return widget.currentTotalGrams - oldSubtotal + _itemSubtotalGrams;
  }

  void _applyPreset(ItemWeightPreset preset, AppL10n l10n) {
    setState(() {
      _selectedPresetName = preset.name;
      _nameController.text = preset.localizedName(l10n);
      _category = preset.category;
      _weightController.text = preset.weightGrams.toString();
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameController.text.trim();
    final weight = int.tryParse(_weightController.text.trim()) ?? 0;

    final result = widget.existingItem != null
        ? widget.existingItem!.copyWith(
            name: name,
            category: _category,
            weightGrams: weight,
            count: _count,
          )
        : PackingItem(
            id: 'item_${DateTime.now().microsecondsSinceEpoch}',
            name: name,
            category: _category,
            weightGrams: weight,
            count: _count,
            isPacked: false,
          );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final hasLimit = widget.weightLimitGrams > 0;
    final projectedOver =
        hasLimit && _projectedTotalGrams > widget.weightLimitGrams;
    final deltaGrams = widget.existingItem != null
        ? _itemSubtotalGrams -
            (widget.existingItem!.weightGrams * widget.existingItem!.count)
        : _itemSubtotalGrams;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Form(
          key: _formKey,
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
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      l10n.cancel,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _isEdit ? l10n.editItemTitle : l10n.addItemTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _submit,
                    child: Text(l10n.save),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // 1タップ重量目安プリセット
              Row(
                children: [
                  const Icon(
                    Icons.scale_outlined,
                    size: 16,
                    color: AppColors.oceanBlue,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.commonItemWeightsTitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kItemWeightPresets.map((preset) {
                  final selected = _selectedPresetName == preset.name;
                  return InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => _applyPreset(preset, l10n),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.oceanBlueSoft
                            : AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selected
                              ? AppColors.oceanBlue
                              : AppColors.cardBorder,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        preset.localizedChipLabel(l10n),
                        style: tabularStyle(
                          TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? AppColors.oceanBlue
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.itemNameLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: l10n.itemNameHint,
                  fillColor: AppColors.cardWhite,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.itemNameRequired;
                  }
                  return null;
                },
                onChanged: (_) {
                  if (_selectedPresetName != null) {
                    setState(() => _selectedPresetName = null);
                  }
                },
              ),
              const SizedBox(height: 14),
              Text(
                l10n.categoryFieldLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kPackingCategories.map((cat) {
                  final selected = _category == cat;
                  return InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => setState(() => _category = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.oceanBlue
                            : AppColors.subtleSurface,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.categoryLabel(cat),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color:
                              selected ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.unitWeightFieldLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _weightController,
                          keyboardType: TextInputType.number,
                          style: tabularStyle(
                            const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          decoration: const InputDecoration(
                            hintText: '0',
                            suffixText: 'g',
                            fillColor: AppColors.cardWhite,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.weightRequired;
                            }
                            final parsed = int.tryParse(value.trim());
                            if (parsed == null || parsed < 0) {
                              return l10n.weightInvalid;
                            }
                            return null;
                          },
                          onChanged: (_) => setState(() {}),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.quantityLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 50,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _StepperCircleButton(
                              icon: Icons.remove,
                              onTap: _count > 1
                                  ? () => setState(() => _count--)
                                  : null,
                            ),
                            SizedBox(
                              width: 36,
                              child: Text(
                                '$_count',
                                textAlign: TextAlign.center,
                                style: tabularStyle(
                                  const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            _StepperCircleButton(
                              icon: Icons.add,
                              onTap: _count < 99
                                  ? () => setState(() => _count++)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // リアルタイム重量プレビュー
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.warmSand,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            _isEdit
                                ? l10n.weightChangeLabel
                                : l10n.addedWeightLabel,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              l10n.weightDeltaBreakdown(
                                deltaGrams,
                                _unitWeightGrams,
                                _count,
                              ),
                              style: tabularStyle(
                                const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.totalWeightPreview(
                              widget.settings.formatWeight(_projectedTotalGrams),
                              hasLimit
                                  ? widget.settings.formatLimit(
                                      widget.weightLimitGrams,
                                      l10n: l10n,
                                    )
                                  : null,
                            ),
                            style: tabularStyle(
                              TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: projectedOver
                                    ? AppColors.coralRed
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                        if (hasLimit)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: projectedOver
                                  ? AppColors.coralRedSoft
                                  : AppColors.travelMintSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              projectedOver
                                  ? l10n.statusOverLimit
                                  : l10n.statusWithinLimit,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: projectedOver
                                    ? AppColors.coralRed
                                    : AppColors.travelMint,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _submit,
                child: Text(
                  _isEdit
                      ? l10n.saveChangesWithWeight(_itemSubtotalGrams)
                      : l10n.addItemWithWeight(_itemSubtotalGrams),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepperCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _StepperCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        icon: Icon(
          icon,
          size: 19,
          color: onTap != null ? AppColors.oceanBlue : AppColors.cardBorder,
        ),
      ),
    );
  }
}
