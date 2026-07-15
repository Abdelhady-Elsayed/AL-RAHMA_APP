import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/adapters.dart';
import 'features/home/data/models/quote.dart';
import 'features/home/data/models/quote_folder.dart';
import 'features/home/data/models/quote_item.dart';
import 'my_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await Hive.initFlutter();

  Hive.registerAdapter(QuoteItemAdapter());
  Hive.registerAdapter(QuoteAdapter());
  Hive.registerAdapter(QuoteFolderAdapter());

  await Hive.openBox<QuoteFolderModel>('quoteFolders');
  runApp(const MyApp());
}

