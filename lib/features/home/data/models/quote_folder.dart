// models/quote_folder.dart
import 'package:hive/hive.dart';
import 'quote.dart';
part 'quote_folder.g.dart';

@HiveType(typeId: 2)
class QuoteFolderModel extends HiveObject {
  @HiveField(0)
  String folderName;

  @HiveField(1)
  List<QuoteModel> quotes;

  QuoteFolderModel({
    required this.folderName,
    required this.quotes,
  });
}
