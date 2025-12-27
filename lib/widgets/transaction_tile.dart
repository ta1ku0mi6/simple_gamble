import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../screens/add_transaction_screen.dart';

class TransactionTile extends StatelessWidget {
  final GambleTransaction transaction;

  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TransactionProvider>();
    final category = provider.getCategoryById(transaction.categoryId);
    final formatter = NumberFormat('#,###');
    final dateFormatter = DateFormat('M/d (E)', 'ja');

    return Dismissible(
      key: Key(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('削除確認'),
            content: const Text('この記録を削除しますか？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('キャンセル'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('削除'),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        provider.deleteTransaction(transaction.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('削除しました')),
        );
      },
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: transaction.amount >= 0
              ? Colors.green.withValues(alpha: 0.2)
              : Colors.red.withValues(alpha: 0.2),
          child: Icon(
            _getCategoryIcon(category?.name ?? ''),
            color: transaction.amount >= 0 ? Colors.green : Colors.red,
          ),
        ),
        title: Text(category?.name ?? '不明'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dateFormatter.format(transaction.date)),
            if (transaction.memo != null && transaction.memo!.isNotEmpty)
              Text(
                transaction.memo!,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        trailing: Text(
          '${transaction.amount >= 0 ? '+' : ''}${formatter.format(transaction.amount)}円',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: transaction.amount >= 0 ? Colors.green : Colors.red,
          ),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddTransactionScreen(
                editTransaction: transaction,
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getCategoryIcon(String categoryName) {
    switch (categoryName) {
      case 'パチンコ':
        return Icons.casino;
      case 'パチスロ':
        return Icons.videogame_asset;
      case '競馬':
        return Icons.directions_run;
      case '競輪':
        return Icons.pedal_bike;
      case '競艇':
        return Icons.directions_boat;
      case 'オートレース':
        return Icons.sports_motorsports;
      case '宝くじ':
        return Icons.confirmation_number;
      default:
        return Icons.attach_money;
    }
  }
}
