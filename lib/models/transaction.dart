import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 1)
class GambleTransaction extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  int amount;

  @HiveField(2)
  String categoryId;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  String? memo;

  GambleTransaction({
    required this.id,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.memo,
  });

  bool get isWin => amount > 0;
  bool get isLoss => amount < 0;
}
