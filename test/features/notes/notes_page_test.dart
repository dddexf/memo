import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:memo_app/app/providers/infrastructure_providers.dart';
import 'package:memo_app/features/notebooks/domain/notebook.dart';
import 'package:memo_app/features/notebooks/domain/notebook_repository.dart';
import 'package:memo_app/features/notes/domain/note.dart';
import 'package:memo_app/features/notes/domain/note_repository.dart';
import 'package:memo_app/features/notes/presentation/pages/notes_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows empty state when there are no notes', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          noteRepositoryProvider.overrideWithValue(_FakeNoteRepository()),
          notebookRepositoryProvider.overrideWithValue(
            _FakeNotebookRepository(<Notebook>[]),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          home: NotesPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.text('Create a note to start your offline memo workspace.'), findsOneWidget);
  });

  testWidgets('renders an existing note title', (tester) async {
    final note = Note(
      id: 'n-1',
      notebookId: null,
      title: 'Pinned memo',
      content: 'Content preview',
      isPinned: true,
      status: NoteStatus.active,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
      deletedAt: null,
      revision: 1,
      syncState: NoteSyncState.synced,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          noteRepositoryProvider.overrideWithValue(_FakeNoteRepository(<Note>[note])),
          notebookRepositoryProvider.overrideWithValue(
            _FakeNotebookRepository(<Notebook>[]),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          home: NotesPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Pinned memo'), findsOneWidget);
    expect(find.byIcon(Icons.push_pin), findsOneWidget);
  });
}

class _FakeNoteRepository implements NoteRepository {
  _FakeNoteRepository([List<Note>? initialNotes])
      : _notes = List<Note>.from(initialNotes ?? const <Note>[]),
        _controller = StreamController<List<Note>>.broadcast() {
    _controller.add(_notes);
  }

  final List<Note> _notes;
  final StreamController<List<Note>> _controller;

  @override
  Future<Note> createNote({
    String? notebookId,
    String title = '',
    String content = '',
  }) async {
    final note = Note(
      id: 'generated',
      notebookId: notebookId,
      title: title,
      content: content,
      isPinned: false,
      status: NoteStatus.active,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
      deletedAt: null,
      revision: 1,
      syncState: NoteSyncState.pending,
    );
    _notes.add(note);
    _controller.add(List<Note>.from(_notes));
    return note;
  }

  @override
  Future<void> deleteNoteToTrash(String id) async {}

  @override
  Future<Note?> getNote(String id) async {
    for (final note in _notes) {
      if (note.id == id) {
        return note;
      }
    }
    return null;
  }

  @override
  Future<List<Note>> listDeletedNotes() async => const <Note>[];

  @override
  Future<List<Note>> listNotes({String? notebookId}) async {
    return List<Note>.from(_notes);
  }

  @override
  Future<void> moveToNotebook(String id, String? notebookId) async {}

  @override
  Future<void> permanentlyDeleteNote(String id) async {}

  @override
  Future<void> restoreNote(String id) async {}

  @override
  Future<void> togglePin(String id) async {}

  @override
  Future<void> updateNote(Note note) async {}

  @override
  Stream<List<Note>> watchDeletedNotes() => Stream<List<Note>>.empty();

  @override
  Stream<Note?> watchNote(String id) => Stream<Note?>.empty();

  @override
  Stream<List<Note>> watchNotes({String? notebookId}) => _controller.stream;
}

class _FakeNotebookRepository implements NotebookRepository {
  _FakeNotebookRepository(this._notebooks);

  final List<Notebook> _notebooks;

  @override
  Future<Notebook> createNotebook(String name) async {
    throw UnimplementedError();
  }

  @override
  Future<Notebook> ensureDefaultNotebook() async {
    return _notebooks.first;
  }

  @override
  Future<Notebook?> getNotebook(String id) async {
    for (final notebook in _notebooks) {
      if (notebook.id == id) {
        return notebook;
      }
    }
    return null;
  }

  @override
  Future<List<Notebook>> listNotebooks() async => List<Notebook>.from(_notebooks);

  @override
  Stream<List<Notebook>> watchNotebooks() {
    return Stream<List<Notebook>>.value(List<Notebook>.from(_notebooks));
  }
}
