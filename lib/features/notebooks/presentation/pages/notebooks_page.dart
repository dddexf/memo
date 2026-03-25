import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/presentation/widgets/app_async_collection_view.dart';
import '../../../notes/presentation/controllers/notes_controller.dart';
import '../controllers/notebooks_controller.dart';

class NotebooksPage extends ConsumerWidget {
  const NotebooksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notebooks = ref.watch(notebooksControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notebooks')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final name = await _showNotebookDialog(context);
          if (name == null || name.trim().isEmpty || !context.mounted) {
            return;
          }
          await ref.read(notebooksControllerProvider.notifier).createNotebook(name);
        },
        child: const Icon(Icons.create_new_folder_outlined),
      ),
      body: AppAsyncCollectionView(
        value: notebooks,
        emptyTitle: 'No notebooks',
        emptyMessage: 'Create a notebook to organize your notes.',
        onRetry: () => ref.invalidate(notebooksControllerProvider),
        builder: (context, items) {
          return ListView(
            children: <Widget>[
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.apps_outlined),
                  title: const Text('All notebooks'),
                  subtitle: const Text('Show every active note'),
                  onTap: () {
                    ref.read(selectedNotebookIdProvider.notifier).state = null;
                    context.pop();
                  },
                ),
              ),
              ...items.map((notebook) {
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: const Icon(Icons.folder_outlined),
                    title: Text(notebook.name),
                    subtitle: const Text('Tap to filter the notes list'),
                    onTap: () {
                      ref.read(selectedNotebookIdProvider.notifier).state =
                          notebook.id;
                      context.pop();
                    },
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Future<String?> _showNotebookDialog(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('New notebook'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Notebook name'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    return result;
  }
}
