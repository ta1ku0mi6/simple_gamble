import 'package:hive/hive.dart';

part 'category.g.dart';

@HiveType(typeId: 0)
class GambleCategory extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int iconCode;

  @HiveField(3)
  bool isDefault;

  @HiveField(4)
  int sortOrder;

  GambleCategory({
    required this.id,
    required this.name,
    required this.iconCode,
    this.isDefault = false,
    this.sortOrder = 0,
  });

  static List<GambleCategory> getDefaultCategories() {
    return [
      GambleCategory(id: 'pachinko', name: 'パチンコ', iconCode: 0xe900, isDefault: true, sortOrder: 0),
      GambleCategory(id: 'slot', name: 'パチスロ', iconCode: 0xe901, isDefault: true, sortOrder: 1),
      GambleCategory(id: 'horse', name: '競馬', iconCode: 0xe902, isDefault: true, sortOrder: 2),
      GambleCategory(id: 'keirin', name: '競輪', iconCode: 0xe903, isDefault: true, sortOrder: 3),
      GambleCategory(id: 'lottery', name: '宝くじ', iconCode: 0xe906, isDefault: true, sortOrder: 4),
    ];
  }
}
