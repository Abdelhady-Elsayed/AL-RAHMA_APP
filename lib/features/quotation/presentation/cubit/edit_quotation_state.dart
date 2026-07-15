abstract class EditQuotationState {}

class EditQuotationInitial extends EditQuotationState {}

class EditQuotationChanged extends EditQuotationState {}

class EditQuotationSaving extends EditQuotationState {}

class EditQuotationSuccess extends EditQuotationState {}

class EditQuotationError extends EditQuotationState {
  final String error;
  EditQuotationError(this.error);
}