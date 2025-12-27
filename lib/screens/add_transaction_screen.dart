import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';

class AddTransactionScreen extends StatefulWidget {
  final GambleTransaction? editTransaction;

  const AddTransactionScreen({super.key, this.editTransaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _memoController = TextEditingController();

  bool _isWin = true;
  String? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();

  bool get isEditing => widget.editTransaction != null;

  @override
  void initState() {
    super.initState();
    if (widget.editTransaction != null) {
      final t = widget.editTransaction!;
      _isWin = t.amount >= 0;
      _amountController.text = t.amount.abs().toString();
      _selectedCategoryId = t.categoryId;
      _selectedDate = t.date;
      _memoController.text = t.memo ?? '';
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final categories = provider.categories;

    if (_selectedCategoryId == null && categories.isNotEmpty) {
      _selectedCategoryId = categories.first.id;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '記録を編集' : '収支を記録'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Win/Loss toggle
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildToggleButton(
                        label: '勝ち',
                        isSelected: _isWin,
                        color: Colors.green,
                        onTap: () => setState(() => _isWin = true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildToggleButton(
                        label: '負け',
                        isSelected: !_isWin,
                        color: Colors.red,
                        onTap: () => setState(() => _isWin = false),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Amount input
            TextFormField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: '金額',
                prefixText: _isWin ? '+' : '-',
                suffixText: '円',
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '金額を入力してください';
                }
                if (int.tryParse(value) == null || int.parse(value) <= 0) {
                  return '正しい金額を入力してください';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Category selector
            DropdownButtonFormField<String>(
              value: _selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'カテゴリ',
                border: OutlineInputBorder(),
              ),
              items: categories.map((category) {
                return DropdownMenuItem<String>(
                  value: category.id,
                  child: Text(category.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategoryId = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'カテゴリを選択してください';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Date picker
            ListTile(
              title: const Text('日付'),
              subtitle: Text(
                DateFormat('yyyy年M月d日 (E)', 'ja').format(_selectedDate),
              ),
              trailing: const Icon(Icons.calendar_today),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
                side: BorderSide(color: Theme.of(context).dividerColor),
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now().add(const Duration(days: 1)),
                );
                if (picked != null) {
                  setState(() {
                    _selectedDate = picked;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Memo input
            TextFormField(
              controller: _memoController,
              decoration: const InputDecoration(
                labelText: 'メモ（任意）',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),

            // Save button
            FilledButton.icon(
              onPressed: _saveTransaction,
              icon: const Icon(Icons.save),
              label: Text(isEditing ? '更新' : '保存'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleButton({
    required String label,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? color : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }

  void _saveTransaction() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<TransactionProvider>();
      final amount = int.parse(_amountController.text);
      final signedAmount = _isWin ? amount : -amount;

      if (isEditing) {
        final updated = widget.editTransaction!
          ..amount = signedAmount
          ..categoryId = _selectedCategoryId!
          ..date = _selectedDate
          ..memo = _memoController.text.isEmpty ? null : _memoController.text;
        provider.updateTransaction(updated);
      } else {
        provider.addTransaction(
          amount: signedAmount,
          categoryId: _selectedCategoryId!,
          date: _selectedDate,
          memo: _memoController.text.isEmpty ? null : _memoController.text,
        );
      }

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isEditing ? '更新しました' : '保存しました')),
      );
    }
  }
}
