import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/localization/app_l10n.dart';
import '../../../../shared/presentation/widgets/error_state_card.dart';
import '../../../notebooks/presentation/controllers/notebooks_controller.dart';
import '../../../tags/presentation/controllers/tags_controller.dart';
import '../controllers/note_editor_controller.dart';

class NoteEditorPage extends ConsumerStatefulWidget {
  const NoteEditorPage({super.key, required this.noteId});

  final String noteId;

  @override
  ConsumerState<NoteEditorPage> createState() => _NoteEditorPageState();
}

class _NoteEditorPageState extends ConsumerState<NoteEditorPage> {
  late final TextEditingController _titleController = TextEditingController();
  late final TextEditingController _contentController = TextEditingController();
  String? _seededForNoteId;

  @override
  void dispose() {
    unawaited(
      ref.read(noteEditorControllerProvider(widget.noteId).notifier).flush(),
    );
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(noteEditorControllerProvider(widget.noteId));
    final controller =
        ref.read(noteEditorControllerProvider(widget.noteId).notifier);
    final notebooks = ref.watch(notebooksControllerProvider);
    final tags = ref.watch(tagsControllerProvider);
    final note = state.note;

    if (note != null && _seededForNoteId != note.id) {
      _seededForNoteId = note.id;
      _titleController.text = note.title;
      _contentController.text = note.content;
    }

    if (state.isLoading && note == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.errorMessage != null && note == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: ErrorStateCard(
            title: context.tr(en: 'Unable to open note', zh: '无法打开笔记'),
            message: state.errorMessage!,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr(en: 'Edit note', zh: '编辑笔记')),
        actions: <Widget>[
          if (state.isSaving)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          IconButton(
            onPressed: () async {
              await controller.moveToTrash();
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            icon: const Icon(Icons.delete_outline),
            tooltip: context.tr(en: 'Move to trash', zh: '移到回收站'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _titleController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              hintText: context.tr(en: 'Title', zh: '标题'),
              border: InputBorder.none,
            ),
            style: Theme.of(context).textTheme.headlineSmall,
            onChanged: controller.setTitle,
          ),
          const SizedBox(height: 12),
          notebooks.when(
            data: (items) {
              return DropdownButtonFormField<String?>(
                initialValue: note?.notebookId,
                decoration: InputDecoration(
                  labelText: context.tr(en: 'Notebook', zh: '分组'),
                  border: const OutlineInputBorder(),
                ),
                items: <DropdownMenuItem<String?>>[
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(context.tr(en: 'No notebook', zh: '不放入分组')),
                  ),
                  ...items.map(
                    (notebook) => DropdownMenuItem<String?>(
                      value: notebook.id,
                      child: Text(notebook.name),
                    ),
                  ),
                ],
                onChanged: controller.setNotebookId,
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (error, stackTrace) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          tags.when(
            data: (items) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        context.tr(en: 'Tags', zh: '标签'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final name = await _showTagDialog(context);
                          if (name == null ||
                              name.trim().isEmpty ||
                              !context.mounted) {
                            return;
                          }
                          final tag =
                              await ref.read(tagsControllerProvider.notifier).createTag(name);
                          await controller.setTagSelection(tag.id, true);
                        },
                        icon: const Icon(Icons.add),
                        label: Text(context.tr(en: 'Add tag', zh: '添加标签')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: items.map((tag) {
                      final selected = state.selectedTagIds.contains(tag.id);
                      return FilterChip(
                        label: Text(tag.name),
                        selected: selected,
                        onSelected: (value) {
                          controller.setTagSelection(tag.id, value);
                        },
                      );
                    }).toList(growable: false),
                  ),
                ],
              );
            },
            loading: () => const LinearProgressIndicator(),
            error: (error, stackTrace) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _contentController,
            minLines: 12,
            maxLines: null,
            decoration: InputDecoration(
              hintText: context.tr(en: 'Write your note...', zh: '写点什么...'),
              border: const OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            onChanged: controller.setContent,
          ),
          const SizedBox(height: 12),
          Text(
            state.lastSavedAt == null
                ? context.tr(en: 'Changes save automatically.', zh: '内容会自动保存。')
                : '${context.tr(en: 'Last saved at ', zh: '最近保存于')}'
                    '${TimeOfDay.fromDateTime(state.lastSavedAt!).format(context)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (state.errorMessage != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              state.errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }

  Future<String?> _showTagDialog(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.tr(en: 'New tag', zh: '新建标签')),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: context.tr(en: 'Tag name', zh: '标签名称'),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.tr(en: 'Cancel', zh: '取消')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: Text(context.tr(en: 'Save', zh: '保存')),
            ),
          ],
        );
      },
    );
    controller.dispose();
    return result;
  }
}
