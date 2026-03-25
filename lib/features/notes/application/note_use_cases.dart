import '../domain/note.dart';
import '../../notebooks/domain/notebook_repository.dart';
import '../domain/note_repository.dart';

class CreateNoteUseCase {
  CreateNoteUseCase(this._repository, this._notebookRepository);

  final NoteRepository _repository;
  final NotebookRepository _notebookRepository;

  Future<Note> call({String? notebookId}) async {
    final resolvedNotebookId = notebookId ??
        (await _notebookRepository.ensureDefaultNotebook()).id;
    return _repository.createNote(notebookId: resolvedNotebookId);
  }
}

class UpdateNoteUseCase {
  UpdateNoteUseCase(this._repository);

  final NoteRepository _repository;

  Future<void> call(Note note) {
    return _repository.updateNote(note);
  }
}

class DeleteNoteToTrashUseCase {
  DeleteNoteToTrashUseCase(this._repository);

  final NoteRepository _repository;

  Future<void> call(String id) {
    return _repository.deleteNoteToTrash(id);
  }
}

class RestoreNoteUseCase {
  RestoreNoteUseCase(this._repository);

  final NoteRepository _repository;

  Future<void> call(String id) {
    return _repository.restoreNote(id);
  }
}

class TogglePinUseCase {
  TogglePinUseCase(this._repository);

  final NoteRepository _repository;

  Future<void> call(String id) {
    return _repository.togglePin(id);
  }
}

class MoveNoteToNotebookUseCase {
  MoveNoteToNotebookUseCase(this._repository);

  final NoteRepository _repository;

  Future<void> call(String id, String? notebookId) {
    return _repository.moveToNotebook(id, notebookId);
  }
}
