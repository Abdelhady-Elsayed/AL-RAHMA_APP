import 'package:al_rahma_co/features/home/data/models/quote_folder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../home/data/models/quote.dart';
import '../../../home/data/models/quote_item.dart';
import '../../../home/data/repo/quote_repo.dart';
import 'create_quotation_state.dart';
import 'quotation_form_cubit.dart';

class CreateQuotationCubit extends Cubit<CreateQuotationState> implements QuotationFormCubit {
  CreateQuotationCubit() : super(CreateQuotationInitial()) {
    loadFolders();
  }
  static CreateQuotationCubit get(context) => BlocProvider.of(context);
  final QuoteRepo quoteRepo = QuoteRepo();
  static const double taxRate = 0.14;

  @override
  final clientNameController = TextEditingController();
  @override
  final subjectController = TextEditingController();
  @override
  DateTime date = DateTime.now();

  @override
  List<QuoteFolderModel> folders = [];
  @override
  QuoteFolderModel? selectedFolder;

  @override
  bool isAddingItem = false;
  @override
  int? editingItemIndex;
  @override
  final descriptionController = TextEditingController();
  @override
  final unitPriceController = TextEditingController();
  @override
  final quantityController = TextEditingController();

  @override
  List<QuoteItemModel> items = [];

  @override
  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);
  @override
  double get taxAmount => subtotal * taxRate;
  @override
  double get grandTotal => subtotal + taxAmount;

  bool get hasUnsavedData =>
      clientNameController.text.trim().isNotEmpty ||
          subjectController.text.trim().isNotEmpty ||
          items.isNotEmpty;

  QuoteModel buildQuoteFromCurrentInput() {
    return QuoteModel(
      clientName: clientNameController.text.trim().isEmpty ? 'Client Name' : clientNameController.text.trim(),
      subject: subjectController.text.trim(),
      date: date,
      items: List.of(items),
    );
  }

  void loadFolders() {
    final result = quoteRepo.getAllFolders();
    result.fold((error) => emit(CreateQuotationError(error)), (loadedFolders) {
      folders = loadedFolders.where((f) => f.folderName != 'Unfiled').toList();
      emit(CreateQuotationChanged());
    });
  }

  @override
  Future<void> addNewFolder(String folderName) async {
    final result = await quoteRepo.addFolder(folderName);
    result.fold(
          (error) => emit(CreateQuotationError(error)),
          (value) => loadFolders(),
    );
  }

  @override
  void setDate(DateTime newDate) {
    date = newDate;
    emit(CreateQuotationChanged());
  }

  @override
  void selectFolder(QuoteFolderModel? folder) {
    selectedFolder = folder;
    emit(CreateQuotationChanged());
  }

  @override
  void showAddItemForm() {
    editingItemIndex = null;
    descriptionController.clear();
    unitPriceController.clear();
    quantityController.clear();
    isAddingItem = true;
    emit(CreateQuotationChanged());
  }

  @override
  void showEditItemForm(int index) {
    final item = items[index];
    editingItemIndex = index;
    descriptionController.text = item.description;
    unitPriceController.text = item.unitPrice.toString();
    quantityController.text = item.quantity.toString();
    isAddingItem = true;
    emit(CreateQuotationChanged());
  }

  @override
  void cancelAddItemForm() {
    isAddingItem = false;
    editingItemIndex = null;
    descriptionController.clear();
    unitPriceController.clear();
    quantityController.clear();
    emit(CreateQuotationChanged());
  }

  @override
  void saveItemForm() {
    final description = descriptionController.text.trim();
    final unitPrice = double.tryParse(unitPriceController.text);
    final quantity = int.tryParse(quantityController.text);

    if (description.isEmpty) {
      emit(CreateQuotationError('Please enter item description'));
      return;
    }
    if (unitPrice == null || unitPrice <= 0) {
      emit(CreateQuotationError('Please enter a valid unit price'));
      return;
    }
    if (quantity == null || quantity <= 0) {
      emit(CreateQuotationError('Please enter a valid quantity'));
      return;
    }

    final newItem = QuoteItemModel(description: description, unitPrice: unitPrice, quantity: quantity);

    if (editingItemIndex != null) {
      items[editingItemIndex!] = newItem;
    } else {
      items.add(newItem);
    }

    descriptionController.clear();
    unitPriceController.clear();
    quantityController.clear();
    isAddingItem = false;
    editingItemIndex = null;
    emit(CreateQuotationChanged());
  }

  @override
  void removeItem(int index) {
    items.removeAt(index);
    if (editingItemIndex != null) {
      if (editingItemIndex == index) {
        isAddingItem = false;
        editingItemIndex = null;
        descriptionController.clear();
        unitPriceController.clear();
        quantityController.clear();
      } else if (editingItemIndex! > index) {
        editingItemIndex = editingItemIndex! - 1;
      }
    }
    emit(CreateQuotationChanged());
  }

  Future<void> saveQuotation() async {
    if (clientNameController.text.trim().isEmpty) {
      emit(CreateQuotationError('Please enter client name'));
      return;
    }
    if (items.isEmpty) {
      emit(CreateQuotationError('Please add at least one item'));
      return;
    }

    emit(CreateQuotationSaving());

    final quote = QuoteModel(
      clientName: clientNameController.text.trim(),
      subject: subjectController.text.trim(),
      date: date,
      items: List.of(items),
    );
    final result = selectedFolder != null
        ? await quoteRepo.addQuoteToFolder(selectedFolder!, quote)
        : await quoteRepo.addQuoteWithoutFolder(quote);

    result.fold(
          (error) => emit(CreateQuotationError(error)),
          (_) => emit(CreateQuotationSuccess()),
    );
  }

  @override
  Future<void> close() {
    clientNameController.dispose();
    subjectController.dispose();
    descriptionController.dispose();
    unitPriceController.dispose();
    quantityController.dispose();
    return super.close();
  }
}