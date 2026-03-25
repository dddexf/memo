import '../domain/notebook.dart';
import '../domain/notebook_repository.dart';

class CreateNotebookUseCase {
  CreateNotebookUseCase(this._repository);

  final NotebookRepository _repository;

  Future<Notebook> call(String name) {
    return _repository.createNotebook(name);
  }
}

class EnsureDefaultNotebookUseCase {
  EnsureDefaultNotebookUseCase(this._repository);

  final NotebookRepository _repository;

  Future<Notebook> call() {
    return _repository.ensureDefaultNotebook();
  }
}
