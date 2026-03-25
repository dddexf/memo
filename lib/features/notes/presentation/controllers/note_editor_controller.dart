import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/infrastructure_providers.dart';
import '../../../../core/utils/debouncer.dart';
import '../../domain/note.dart';

final noteEditorControllerProvider =
    NotifierProvider.autoDispose.family<NoteEditorController,
        NoteEditorState, String>(NoteEditorController.new);

class NoteEditorState {
  const NoteEditorState({
    required this.noteId,
    this.note,
    this.selectedTagIds = const <String>[],
    this.isLoading = true,
    this.isSaving = false,
    this.errorMessage,
    this.lastSavedAt,
  });

  final String noteId;
  final Note? note;
  final List<String> selectedTagIds;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;
  final DateTime? lastSavedAt;

  static const Object _unset = Object();

  factory NoteEditorState.loading(String noteId) {
    return NoteEditorState(noteId: noteId);
  }

  NoteEditorState copyWith({
    Object? note = _unset,
    List<String>? selectedTagIds,
    bool? isLoading,
    bool? isSaving,
    Object? errorMessage = _unset,
    Object? lastSavedAt = _unset,
  }) {
    return NoteEditorState(
      noteId: noteId,
      note: identical(note, _unset) ? this.note : note as Note?,
      selectedTagIds: selectedTagIds ?? this.selectedTagIds,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
      lastSavedAt: identical(lastSavedAt, _unset)
          ? this.lastSavedAt
          : lastSavedAt as DateTime?,
    );
  }
}

class NoteEditorController
    extends AutoDisposeFamilyNotifier<NoteEditorState, String> {
  late final Debouncer _debouncer =
      Debouncer(const Duration(milliseconds: 350));
  late final String _noteId;
  var _didLoad = false;
  var _isDisposed = false;

  @override
  NoteEditorState build(String noteId) {
    _noteId = noteId;
    ref.onDispose(() {
      _isDisposed = true;
      unawaited(flush());
      _debouncer.dispose();
    });

    if (!_didLoad) {
      _didLoad = true;
      Future<void>.microtask(_load);
    }

    return NoteEditorState.loading(noteId);
  }

  Future<void> flush() {
    return _debouncer.flush();
  }

  void setTitle(String value) {
    final note = state.note;
    if (note == null) {
      return;
    }

    state = state.copyWith(note: note.copyWith(title: value));
    _debouncer.run(_saveDraft);
  }

  void setContent(String value) {
    final note = state.note;
    if (note == null) {
      return;
    }

    state = state.copyWith(note: note.copyWith(content: value));
    _debouncer.run(_saveDraft);
  }

  Future<void> setNotebookId(String? notebookId) async {
    final note = state.note;
    if (note == null || note.notebookId == notebookId) {
      return;
    }

    final updated = note.copyWith(notebookId: notebookId);
    state = state.copyWith(note: updated);
    await _runMutation(
      () => ref
          .read(moveNoteToNotebookUseCaseProvider)
          .call(updated.id, notebookId),
    );
  }

  Future<void> setTagSelection(String tagId, bool isSelected) async {
    final note = state.note;
    if (note == null) {
      return;
    }

    final selected = state.selectedTagIds.toSet();
    if (isSelected) {
      selected.add(tagId);
    } else {
      selected.remove(tagId);
    }

    final updatedIds = selected.toList(growable: false)..sort();
    state = state.copyWith(selectedTagIds: updatedIds);
    await _runMutation(
      () => ref.read(bindTagsToNoteUseCaseProvider).call(note.id, updatedIds),
    );
  }

  Future<void> moveToTrash() async {
    final note = state.note;
    if (note == null) {
      return;
    }

    await flush();
    await _runMutation(
      () => ref.read(deleteNoteToTrashUseCaseProvider).call(note.id),
    );
  }

  Future<void> _load() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final note = await ref.read(noteRepositoryProvider).getNote(_noteId);
      if (note == null) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Note not found',
        );
        return;
      }

      final selectedTagIds =
          await ref.read(tagRepositoryProvider).listTagIdsForNote(_noteId);
      state = state.copyWith(
        note: note,
        selectedTagIds: selectedTagIds,
        isLoading: false,
        errorMessage: null,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> _saveDraft() async {
    final note = state.note;
    if (note == null) {
      return;
    }

    await _runMutation(() => ref.read(updateNoteUseCaseProvider).call(note));
  }

  Future<void> _runMutation(Future<void> Function() mutation) async {
    if (_isDisposed) {
      return;
    }
    state = state.copyWith(isSaving: true, errorMessage: null);
    try {
      await mutation();
      if (_isDisposed) {
        return;
      }
      final refreshed = await ref.read(noteRepositoryProvider).getNote(_noteId);
      if (_isDisposed) {
        return;
      }
      state = state.copyWith(
        note: refreshed ?? state.note,
        isSaving: false,
        lastSavedAt: DateTime.now(),
      );
    } catch (error) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: error.toString(),
      );
    }
  }
}
