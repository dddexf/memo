import '../domain/tag_repository.dart';

class BindTagsToNoteUseCase {
  BindTagsToNoteUseCase(this._repository);

  final TagRepository _repository;

  Future<void> call(String noteId, List<String> tagIds) {
    return _repository.bindTagsToNote(noteId, tagIds);
  }
}
