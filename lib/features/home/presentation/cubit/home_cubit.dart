import 'package:al_rahma_co/features/home/data/models/quote_item.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/quote.dart';
import '../../data/models/quote_folder.dart';
import '../../data/repo/quote_repo.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  final QuoteRepo quoteRepo = QuoteRepo();
  static HomeCubit get(context) => BlocProvider.of(context);

void loadFolders(){
  emit(HomeLoading());
  var result = quoteRepo.getAllFolders();
  result.fold(
    (error) => emit(HomeError(error)),
    (folders) => emit(HomeHasData(folders)),
  );
}
Future<void> addFolder(String folderName) async {
  var result = await quoteRepo.addFolder(folderName);
  result.fold(
      (error) => emit(HomeError(error)),
      (folder) => loadFolders()
  );
}
Future<void> deleteFolder(QuoteFolderModel folder) async {
  var result = await quoteRepo.deleteFolder(folder);
  result.fold(
      (error) => emit(HomeError(error)),
      (folder) => loadFolders()
  );
}
  Future<void> addQuoteToFolder(QuoteFolderModel folder, QuoteModel quote) async {
    var result = await quoteRepo.addQuoteToFolder(folder, quote);
    result.fold(
          (error) => emit(HomeError(error)),
          (_) => loadFolders(),
    );
  }

  Future<void> deleteQuote(QuoteFolderModel folder, QuoteModel quote) async {
    var result = await quoteRepo.deleteQuoteFromFolder(folder, quote);
    result.fold(
          (error) => emit(HomeError(error)),
          (_) => loadFolders(),
    );
  }

  Future<void> updateQuoteItems(QuoteModel quote, List<QuoteItemModel> items) async {
    var result = await quoteRepo.updateQuoteInFolder(quote, items);
    result.fold(
          (error) => emit(HomeError(error)),
          (_) => loadFolders(),
    );
  }
}