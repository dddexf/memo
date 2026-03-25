import 'note.dart';

abstract class NoteRepository {
  Future<Note> createNote({
    String? notebookId,
    String title = '',
    String content = '',
  });

  Future<void> updateNote(Note note);
  Future<void> deleteNoteToTrash(String id);
  Future<void> restoreNote(String id);
  Future<void> permanentlyDeleteNote(String id);
  Future<void> togglePin(String id);
  Future<void> moveToNotebook(String id, String? notebookId);
  Future<Note?> getNote(String id);
  Future<List<Note>> listNotes({String? notebookId});
  Future<List<Note>> listDeletedNotes();
  Stream<List<Note>> watchNotes({String? notebookId});
  Stream<List<Note>> watchDeletedNotes();
  Stream<Note?> watchNote(String id);
}
