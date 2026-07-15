import 'package:al_rahma_co/features/home/data/models/quote_folder.dart';
import 'package:dartz/dartz.dart';
import 'package:hive/hive.dart';

import '../models/quote.dart';
import '../models/quote_item.dart';

class QuoteRepo {
  Box<QuoteFolderModel> get _box => Hive.box<QuoteFolderModel>('quoteFolders');

  Either<String, List<QuoteFolderModel>> getAllFolders() {
    try {
      return right(_box.values.toList());
    } catch (e) {
      return left('An error occurred while fetching folders');
    }
  }

  Future<Either<String, void>> addFolder(String folderName) async {
    try {
      await _box.add(QuoteFolderModel(folderName: folderName, quotes: []));
      return right(null);
    } catch (e) {
      return left('An error occurred while adding the folder');
    }
  }

  Future<Either<String, void>> deleteFolder(QuoteFolderModel folder) async {
    try {
      await folder.delete();
      return right(null);
    } catch (e) {
      return left('An error occurred while deleting the folder');
    }
  }

  Future<Either<String, void>> addQuoteToFolder(
    QuoteFolderModel folder,
    QuoteModel quote,
  ) async {
    try {
      folder.quotes.add(quote);
      await folder.save();
      return right(null);
    } catch (e) {
      return left('An error occurred while adding the quotation');
    }
  }

  Future<Either<String, void>> deleteQuoteFromFolder(
    QuoteFolderModel folder,
    QuoteModel quote,
  ) async {
    try {
      folder.quotes.remove(quote);
      await folder.save();
      return right(null);
    } catch (e) {
      return left('An error occurred while deleting the quotation');
    }
  }

  Future<Either<String, void>> updateQuote({
    required QuoteFolderModel originFolder,
    required QuoteModel quote,
    required QuoteFolderModel? newFolder,
  }) async {
    try {
      final targetFolder = newFolder ?? await _getOrCreateUnfiledFolder();

      if (targetFolder.key == originFolder.key) {
        // نفس الفولدر - يكفي نحفظ الفولدر نفسه
        await originFolder.save();
      } else {
        // اتنقل لفولدر مختلف
        originFolder.quotes.remove(quote);
        await originFolder.save();
        targetFolder.quotes.add(quote);
        await targetFolder.save();
      }
      return const Right(null);
    } catch (e) {
      return left('An error occurred while updating the quotation');
    }
  }

  Future<Either<String, void>> updateQuoteInFolder(
    QuoteModel quote,
    List<QuoteItemModel> items,
  ) async {
    try {
      quote.items = items;
      await quote.save();
      return right(null);
    } catch (e) {
      return left('An error occurred while updating the quotation');
    }
  }

  Future<Either<String, void>> addQuoteWithoutFolder(QuoteModel quote) async {
    try {
      final unfiled = await _getOrCreateUnfiledFolder();
      unfiled.quotes.add(quote);
      await unfiled.save();
      return const Right(null);
    } catch (e) {
      return left('An error occurred while saving the quotation');
    }
  }

  // Future<Either<String, void>> updateQuote({
  //   required QuoteFolderModel originFolder,
  //   required QuoteModel quote,
  //   required QuoteFolderModel? newFolder,
  // }) async {
  //   try {
  //     await quote.save();
  //     final targetFolder = newFolder ?? await _getOrCreateUnfiledFolder();
  //     if (targetFolder.key != originFolder.key) {
  //       originFolder.quotes.remove(quote);
  //       await originFolder.save();
  //       targetFolder.quotes.add(quote);
  //       await targetFolder.save();
  //     }
  //     return const Right(null);
  //   } catch (e) {
  //     return left('An error occurred while updating the quotation');
  //   }
  // }

  Future<QuoteFolderModel> _getOrCreateUnfiledFolder() async {
    for (final folder in _box.values) {
      if (folder.folderName == 'Unfiled') return folder;
    }
    final folder = QuoteFolderModel(folderName: 'Unfiled', quotes: []);
    await _box.add(folder);
    return folder;
  }
}
