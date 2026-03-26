import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/presentation/widgets/app_async_collection_view.dart';
import '../../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../../shared/presentation/widgets/note_list_tile.dart';
import '../../../notebooks/presentation/controllers/notebooks_controller.dart';
import '../controllers/notes_controller.dart';

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesControllerProvider);
    final notebooks = ref.watch(notebooksControllerProvider);
    final selectedNotebookId = ref.watch(selectedNotebookIdProvider);

    return AppShellScaffold(
      title: 'Notes',
      selectedIndex: 0,
      actions: <Widget>[
        IconButton(
          onPressed: () => context.push('/notebooks'),
          icon: const Icon(Icons.folder_outlined),
          tooltip: 'Notebooks',
        ),
        IconButton(
          onPressed: () => context.push('/trash'),
          icon: const Icon(Icons.delete_outline),
          tooltip: 'Trash',
        ),
      ],
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final note = await ref.read(notesControllerProvider.notifier).createNote();
          if (context.mounted) {
            context.push('/note/${note.id}');
          }
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: notebooks.when(
              data: (items) {
                return DropdownButtonFormField<String?>(
                  initialValue: selectedNotebookId,
                  decoration: const InputDecoration(
                    labelText: 'Notebook filter',
                    border: OutlineInputBorder(),
                  ),
                  items: <DropdownMenuItem<String?>>[
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All notebooks'),
                    ),
                    ...items.map(
                      (notebook) => DropdownMenuItem<String?>(
                        value: notebook.id,
                        child: Text(notebook.name),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    ref.read(notesControllerProvider.notifier).selectNotebook(value);
                  },
                );
              },
              loading: () => const LinearProgressIndicator(),
              error: (error, stackTrace) => const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: AppAsyncCollectionView(
              value: notes,
              emptyTitle: 'No notes yet',
              emptyMessage:
                  'Create a note to start your offline memo workspace.',
              onRetry: () => ref.invalidate(notesControllerProvider),
              builder: (context, items) {
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final note = items[index];
                    return NoteListTile(
                      note: note,
                      onTap: () => context.push('/note/${note.id}'),
                      onTogglePin: () {
                        ref.read(notesControllerProvider.notifier).togglePin(note.id);
                      },
                      onDelete: () {
                        ref
                            .read(notesControllerProvider.notifier)
                            .deleteToTrash(note.id);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
