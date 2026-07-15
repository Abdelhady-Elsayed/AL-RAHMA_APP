abstract class CreateQuotationState {}

class CreateQuotationInitial extends CreateQuotationState {}

class CreateQuotationChanged extends CreateQuotationState {}

class CreateQuotationSaving extends CreateQuotationState {}

class CreateQuotationSuccess extends CreateQuotationState {
}

class CreateQuotationError extends CreateQuotationState {
  final String error;
  CreateQuotationError(this.error);
}