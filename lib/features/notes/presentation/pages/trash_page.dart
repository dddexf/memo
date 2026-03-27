import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/localization/app_l10n.dart';
import '../../../../shared/presentation/widgets/app_async_collection_view.dart';
import '../../../../shared/presentation/widgets/note_list_tile.dart';
import '../controllers/trash_controller.dart';

class TrashPage extends ConsumerWidget {
  const TrashPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trashNotes = ref.watch(trashControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr(en: 'Trash', zh: '回收站'))),
      body: AppAsyncCollectionView(
        value: trashNotes,
        emptyTitle: context.tr(en: 'Trash is empty', zh: '回收站为空'),
        emptyMessage: context.tr(
          en: 'Deleted notes stay here until you restore or remove them.',
          zh: '删除的笔记会先放在这里，你可以恢复或彻底删除。',
        ),
        onRetry: () => ref.invalidate(trashControllerProvider),
        builder: (context, items) {
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final note = items[index];
              return NoteListTile(
                note: note,
                onRestore: () {
                  ref.read(trashControllerProvider.notifier).restore(note.id);
                },
                onDeleteForever: () {
                  ref
                      .read(trashControllerProvider.notifier)
                      .deleteForever(note.id);
                },
              );
            },
          );
        },
      ),
    );
  }
}
