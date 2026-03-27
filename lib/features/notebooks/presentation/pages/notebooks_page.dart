import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_l10n.dart';
import '../../../../shared/presentation/widgets/app_async_collection_view.dart';
import '../../../notes/presentation/controllers/notes_controller.dart';
import '../controllers/notebooks_controller.dart';

class NotebooksPage extends ConsumerWidget {
  const NotebooksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notebooks = ref.watch(notebooksControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr(en: 'Notebooks', zh: '分组'))),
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
        emptyTitle: context.tr(en: 'No notebooks', zh: '还没有分组'),
        emptyMessage: context.tr(
          en: 'Create a notebook to organize your notes.',
          zh: '创建分组来整理笔记。',
        ),
        onRetry: () => ref.invalidate(notebooksControllerProvider),
        builder: (context, items) {
          return ListView(
            children: <Widget>[
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const Icon(Icons.apps_outlined),
                  title: Text(context.tr(en: 'All notebooks', zh: '全部分组')),
                  subtitle: Text(
                    context.tr(en: 'Show every active note', zh: '显示所有活动笔记'),
                  ),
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
                    subtitle: Text(
                      context.tr(en: 'Tap to filter the notes list', zh: '点击后筛选备忘录列表'),
                    ),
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
          title: Text(context.tr(en: 'New notebook', zh: '新建分组')),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: context.tr(en: 'Notebook name', zh: '分组名称'),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.tr(en: 'Cancel', zh: '取消')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: Text(context.tr(en: 'Create', zh: '创建')),
            ),
          ],
        );
      },
    );
    controller.dispose();
    return result;
  }
}
