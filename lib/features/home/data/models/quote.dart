// models/quote.dart
import 'package:hive/hive.dart';
import 'quote_item.dart';
part 'quote.g.dart';
@HiveType(typeId: 1)
class QuoteModel extends HiveObject {
  @HiveField(0)
  String clientName;

  @HiveField(1)
  String subject;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  List<QuoteItemModel> items;

  QuoteModel({
    required this.clientName,
    required this.subject,
    required this.date,
    required this.items,
  });

  double get totalPrice => items.fold(0, (sum, item) => sum + item.totalPrice);
}