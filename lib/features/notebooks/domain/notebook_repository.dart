import 'notebook.dart';

abstract class NotebookRepository {
  Future<List<Notebook>> listNotebooks();
  Stream<List<Notebook>> watchNotebooks();
  Future<Notebook?> getNotebook(String id);
  Future<Notebook> createNotebook(String name);
  Future<Notebook> ensureDefaultNotebook();
}
