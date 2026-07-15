import '../../data/models/quote_folder.dart';

abstract class HomeState{}
class HomeInitial extends HomeState {}
class HomeEmpty extends HomeState {}
class HomeLoading extends HomeState {}
class HomeHasData extends HomeState {
  late final List<QuoteFolderModel> folders;
  HomeHasData(this.folders);
}
class HomeError extends HomeState {
  late final String message;
  HomeError(this.message);
}