import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/trip_provider.dart';

/// 新規の旅行を登録し、パッキングリストを自動生成する画面。
class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key});

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String _name = '';
  DateTime _departureDate = DateTime.now().add(const Duration(days: 1));
  int _durationDays = 3;
  String _purpose = '観光';
  String _climate = '暖かい';
  int _weightLimitGrams = 0; // 0 は制限なし

  final List<String> _purposes = ['観光', 'ビジネス', 'アウトドア'];
  final List<String> _climates = ['暖かい', '寒い', '雨'];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _departureDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _departureDate) {
      setState(() {
        _departureDate = picked;
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      context.read<TripProvider>().addTrip(
        name: _name,
        departureDate: _departureDate,
        durationDays: _durationDays,
        purpose: _purpose,
        climate: _climate,
        weightLimitGrams: _weightLimitGrams,
      );

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy/MM/dd');

    return Scaffold(
      appBar: AppBar(
        title: const Text('旅行の作成'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 旅行名
              TextFormField(
                decoration: const InputDecoration(
                  labelText: '旅行名 (例: 東京出張、ハワイ旅行)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '旅行名を入力してください';
                  }
                  return null;
                },
                onSaved: (value) => _name = value ?? '',
              ),
              const SizedBox(height: 16),

              // 出発日
              ListTile(
                title: Text('出発日: ${dateFormat.format(_departureDate)}'),
                trailing: const Icon(Icons.calendar_today),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 16),

              // 旅行日数
              TextFormField(
                initialValue: _durationDays.toString(),
                decoration: const InputDecoration(
                  labelText: '旅行日数 (日)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '日数を入力してください';
                  }
                  final days = int.tryParse(value);
                  if (days == null || days <= 0) {
                    return '1以上の数値を入力してください';
                  }
                  return null;
                },
                onSaved: (value) => _durationDays = int.parse(value!),
              ),
              const SizedBox(height: 16),

              // 目的
              DropdownButtonFormField<String>(
                initialValue: _purpose,
                decoration: const InputDecoration(
                  labelText: '旅行の目的',
                  border: OutlineInputBorder(),
                ),
                items: _purposes.map((p) {
                  return DropdownMenuItem(
                    value: p,
                    child: Text(p),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _purpose = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // 気候
              DropdownButtonFormField<String>(
                initialValue: _climate,
                decoration: const InputDecoration(
                  labelText: '旅行先の気候',
                  border: OutlineInputBorder(),
                ),
                items: _climates.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(c),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _climate = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // 制限重量（グラム）
              TextFormField(
                initialValue: '',
                decoration: const InputDecoration(
                  labelText: '制限重量 (グラム) ※任意 (例: 7000)',
                  helperText: 'LCCの機内持ち込み制限などに。空欄は無制限',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final weight = int.tryParse(value);
                    if (weight == null || weight < 0) {
                      return '正しい重量を入力してください';
                    }
                  }
                  return null;
                },
                onSaved: (value) {
                  if (value == null || value.isEmpty) {
                    _weightLimitGrams = 0;
                  } else {
                    _weightLimitGrams = int.tryParse(value) ?? 0;
                  }
                },
              ),
              const SizedBox(height: 32),

              // 作成ボタン
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('パッキングリストを自動生成'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
