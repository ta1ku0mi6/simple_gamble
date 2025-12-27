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

  GambleCategory({
    required this.id,
    required this.name,
    required this.iconCode,
    this.isDefault = false,
  });

  static List<GambleCategory> getDefaultCategories() {
    return [
      GambleCategory(id: 'pachinko', name: 'パチンコ', iconCode: 0xe900, isDefault: true),
      GambleCategory(id: 'slot', name: 'パチスロ', iconCode: 0xe901, isDefault: true),
      GambleCategory(id: 'horse', name: '競馬', iconCode: 0xe902, isDefault: true),
      GambleCategory(id: 'keirin', name: '競輪', iconCode: 0xe903, isDefault: true),
      GambleCategory(id: 'boat', name: '競艇', iconCode: 0xe904, isDefault: true),
      GambleCategory(id: 'auto', name: 'オートレース', iconCode: 0xe905, isDefault: true),
      GambleCategory(id: 'lottery', name: '宝くじ', iconCode: 0xe906, isDefault: true),
      GambleCategory(id: 'other', name: 'その他', iconCode: 0xe907, isDefault: true),
    ];
  }
}
