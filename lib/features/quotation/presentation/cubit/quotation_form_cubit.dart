import 'package:flutter/material.dart';

import '../../../home/data/models/quote_folder.dart';
import '../../../home/data/models/quote_item.dart';

abstract class QuotationFormCubit {
  TextEditingController get clientNameController;
  TextEditingController get subjectController;
  DateTime get date;

  List<QuoteFolderModel> get folders;
  QuoteFolderModel? get selectedFolder;

  bool get isAddingItem;
  int? get editingItemIndex;
  TextEditingController get descriptionController;
  TextEditingController get unitPriceController;
  TextEditingController get quantityController;

  List<QuoteItemModel> get items;
  double get subtotal;
  double get taxAmount;
  double get grandTotal;

  void setDate(DateTime newDate);
  void selectFolder(QuoteFolderModel? folder);
  Future<void> addNewFolder(String name);

  void showAddItemForm();
  void showEditItemForm(int index);
  void cancelAddItemForm();
  void saveItemForm();
  void removeItem(int index);
}