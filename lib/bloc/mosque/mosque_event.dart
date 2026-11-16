import 'package:arabic_tour/data/models/mosque.dart';

abstract class MosqueEvent {}

class FetchAllMosques extends MosqueEvent {
  final bool onlyActive;
  FetchAllMosques({this.onlyActive = true});
}

class LoadMoreMosques extends MosqueEvent {}

class SearchMosquesEvent extends MosqueEvent {
  final String query;
  SearchMosquesEvent(this.query);
}

class AddMosqueEvent extends MosqueEvent {
  final MosqueModel mosque;
  AddMosqueEvent(this.mosque);
}

class UpdateMosqueEvent extends MosqueEvent {
  final String id;
  final MosqueModel mosque;
  UpdateMosqueEvent({required this.id, required this.mosque});
}

class DeleteMosqueEvent extends MosqueEvent {
  final String id;
  DeleteMosqueEvent(this.id);
}

class DeleteMultipleMosquesEvent extends MosqueEvent {
  final List<String> ids;
  DeleteMultipleMosquesEvent(this.ids);
}
