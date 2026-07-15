import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../home/data/models/quote.dart';
import '../../../home/data/models/quote_folder.dart';
import '../../../home/data/models/quote_item.dart';
import '../../../home/data/repo/quote_repo.dart';
import 'edit_quotation_state.dart';
import 'quotation_form_cubit.dart';

class EditQuotationCubit extends Cubit<EditQuotationState> implements QuotationFormCubit {
  EditQuotationCubit({required this.originFolder, required this.quote})
      : clientNameController = TextEditingController(text: quote.clientName),
        subjectController = TextEditingController(text: quote.subject),
        date = quote.date,
        items = List.of(quote.items),
        _originalClientName = quote.clientName,
        _originalSubject = quote.subject,
        _originalDate = quote.date,
        _originalItems = List.of(quote.items),
        super(EditQuotationInitial()) {
    selectedFolder = originFolder.folderName == 'Unfiled' ? null : originFolder;
    loadFolders();
  }

  final QuoteFolderModel originFolder;
  final QuoteModel quote;

  final QuoteRepo quoteRepo = QuoteRepo();
  static const double taxRate = 0.14;

  final String _originalClientName;
  final String _originalSubject;
  final DateTime _originalDate;
  final List<QuoteItemModel> _originalItems;

  @override
  final TextEditingController clientNameController;
  @override
  final TextEditingController subjectController;
  @override
  DateTime date;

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
  List<QuoteItemModel> items;

  @override
  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);
  @override
  double get taxAmount => subtotal * taxRate;
  @override
  double get grandTotal => subtotal + taxAmount;

  bool get hasUnsavedData {
    if (clientNameController.text.trim() != _originalClientName) return true;
    if (subjectController.text.trim() != _originalSubject) return true;
    if (date != _originalDate) return true;
    if (items.length != _originalItems.length) return true;
    for (var i = 0; i < items.length; i++) {
      final a = items[i];
      final b = _originalItems[i];
      if (a.description != b.description || a.unitPrice != b.unitPrice || a.quantity != b.quantity) {
        return true;
      }
    }
    final currentFolderKey = selectedFolder?.key;
    final originalFolderKey = originFolder.folderName == 'Unfiled' ? null : originFolder.key;
    return currentFolderKey != originalFolderKey;
  }

  QuoteModel buildPreviewQuote() {
    return QuoteModel(
      clientName: clientNameController.text.trim().isEmpty ? 'Client Name' : clientNameController.text.trim(),
      subject: subjectController.text.trim(),
      date: date,
      items: List.of(items),
    );
  }

  void loadFolders() {
    final result = quoteRepo.getAllFolders();
    result.fold((error) => emit(EditQuotationError(error)), (loadedFolders) {
      folders = loadedFolders.where((f) => f.folderName != 'Unfiled').toList();
      emit(EditQuotationChanged());
    });
  }

  @override
  Future<void> addNewFolder(String name) async {
    final result = await quoteRepo.addFolder(name);
    result.fold((error) => emit(EditQuotationError(error)), (_) => loadFolders());
  }

  @override
  void setDate(DateTime newDate) {
    date = newDate;
    emit(EditQuotationChanged());
  }

  @override
  void selectFolder(QuoteFolderModel? folder) {
    selectedFolder = folder;
    emit(EditQuotationChanged());
  }

  @override
  void showAddItemForm() {
    editingItemIndex = null;
    descriptionController.clear();
    unitPriceController.clear();
    quantityController.clear();
    isAddingItem = true;
    emit(EditQuotationChanged());
  }

  @override
  void showEditItemForm(int index) {
    final item = items[index];
    editingItemIndex = index;
    descriptionController.text = item.description;
    unitPriceController.text = item.unitPrice.toString();
    quantityController.text = item.quantity.toString();
    isAddingItem = true;
    emit(EditQuotationChanged());
  }

  @override
  void cancelAddItemForm() {
    isAddingItem = false;
    editingItemIndex = null;
    descriptionController.clear();
    unitPriceController.clear();
    quantityController.clear();
    emit(EditQuotationChanged());
  }

  @override
  void saveItemForm() {
    final description = descriptionController.text.trim();
    final unitPrice = double.tryParse(unitPriceController.text);
    final quantity = int.tryParse(quantityController.text);

    if (description.isEmpty) {
      emit(EditQuotationError('Please enter item description'));
      return;
    }
    if (unitPrice == null || unitPrice <= 0) {
      emit(EditQuotationError('Please enter a valid unit price'));
      return;
    }
    if (quantity == null || quantity <= 0) {
      emit(EditQuotationError('Please enter a valid quantity'));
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
    emit(EditQuotationChanged());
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
    emit(EditQuotationChanged());
  }

  Future<void> saveQuotation() async {
    if (clientNameController.text.trim().isEmpty) {
      emit(EditQuotationError('Please enter client name'));
      return;
    }
    if (items.isEmpty) {
      emit(EditQuotationError('Please add at least one item'));
      return;
    }

    emit(EditQuotationSaving());

    quote.clientName = clientNameController.text.trim();
    quote.subject = subjectController.text.trim();
    quote.date = date;
    quote.items = List.of(items);

    final result = await quoteRepo.updateQuote(
      originFolder: originFolder,
      quote: quote,
      newFolder: selectedFolder,
    );

    result.fold((error) => emit(EditQuotationError(error)), (_) => emit(EditQuotationSuccess()));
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