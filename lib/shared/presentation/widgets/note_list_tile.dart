import 'package:flutter/material.dart';

import '../../../app/localization/app_l10n.dart';
import '../../../features/notes/domain/note.dart';

class NoteListTile extends StatelessWidget {
  const NoteListTile({
    super.key,
    required this.note,
    this.subtitle,
    this.onTap,
    this.onTogglePin,
    this.onDelete,
    this.onRestore,
    this.onDeleteForever,
  });

  final Note note;
  final String? subtitle;
  final VoidCallback? onTap;
  final VoidCallback? onTogglePin;
  final VoidCallback? onDelete;
  final VoidCallback? onRestore;
  final VoidCallback? onDeleteForever;

  @override
  Widget build(BuildContext context) {
    final hasActions = onTogglePin != null ||
        onDelete != null ||
        onRestore != null ||
        onDeleteForever != null;
    final preview = note.content.trim().isEmpty
        ? context.tr(en: 'Empty note', zh: '空白笔记')
        : note.content.trim();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        title: Text(
          note.title.trim().isEmpty
              ? context.tr(en: 'Untitled', zh: '无标题')
              : note.title.trim(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          subtitle ?? preview,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        leading: note.isPinned
            ? const Icon(Icons.push_pin, size: 18)
            : const Icon(Icons.note_outlined),
        trailing: hasActions
            ? PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'pin':
                      onTogglePin?.call();
                      return;
                    case 'delete':
                      onDelete?.call();
                      return;
                    case 'restore':
                      onRestore?.call();
                      return;
                    case 'delete_forever':
                      onDeleteForever?.call();
                      return;
                  }
                },
                itemBuilder: (context) => <PopupMenuEntry<String>>[
                  if (onTogglePin != null)
                    PopupMenuItem<String>(
                      value: 'pin',
                      child: Text(
                        note.isPinned
                            ? context.tr(en: 'Unpin', zh: '取消置顶')
                            : context.tr(en: 'Pin', zh: '置顶'),
                      ),
                    ),
                  if (onDelete != null)
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Text(context.tr(en: 'Move to trash', zh: '移到回收站')),
                    ),
                  if (onRestore != null)
                    PopupMenuItem<String>(
                      value: 'restore',
                      child: Text(context.tr(en: 'Restore', zh: '恢复')),
                    ),
                  if (onDeleteForever != null)
                    PopupMenuItem<String>(
                      value: 'delete_forever',
                      child: Text(context.tr(en: 'Delete forever', zh: '彻底删除')),
                    ),
                ],
              )
            : null,
      ),
    );
  }
}
