import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_l10n.dart';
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
      title: context.tr(en: 'Notes', zh: '备忘录'),
      selectedIndex: 0,
      actions: <Widget>[
        IconButton(
          onPressed: () => context.push('/notebooks'),
          icon: const Icon(Icons.folder_outlined),
          tooltip: context.tr(en: 'Notebooks', zh: '分组'),
        ),
        IconButton(
          onPressed: () => context.push('/trash'),
          icon: const Icon(Icons.delete_outline),
          tooltip: context.tr(en: 'Trash', zh: '回收站'),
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
                  decoration: InputDecoration(
                    labelText: context.tr(en: 'Notebook filter', zh: '分组筛选'),
                    border: const OutlineInputBorder(),
                  ),
                  items: <DropdownMenuItem<String?>>[
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(context.tr(en: 'All notebooks', zh: '全部分组')),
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
              emptyTitle: context.tr(en: 'No notes yet', zh: '还没有笔记'),
              emptyMessage: context.tr(
                en: 'Create a note to start your offline memo workspace.',
                zh: '新建一条笔记，开始你的离线备忘录。',
              ),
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
