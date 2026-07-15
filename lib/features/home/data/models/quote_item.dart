import 'package:hive/hive.dart';
part 'quote_item.g.dart';

@HiveType(typeId: 0)
class QuoteItemModel extends HiveObject{
  @HiveField(0)
  String description;
  @HiveField(1)
  double unitPrice;
  @HiveField(2)
  int quantity;
  QuoteItemModel({
    required this.description,
    required this.unitPrice,
    required this.quantity,
  });
  double get totalPrice => unitPrice * quantity;

}