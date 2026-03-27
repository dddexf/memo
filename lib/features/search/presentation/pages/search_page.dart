import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/localization/app_l10n.dart';
import '../../../../shared/presentation/widgets/app_async_collection_view.dart';
import '../../../../shared/presentation/widgets/app_shell_scaffold.dart';
import '../../../../shared/presentation/widgets/empty_state_card.dart';
import '../../../../shared/presentation/widgets/note_list_tile.dart';
import '../controllers/search_controller.dart';

class SearchPage extends ConsumerWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchQueryProvider);
    final results = ref.watch(searchControllerProvider);

    return AppShellScaffold(
      title: context.tr(en: 'Search', zh: '搜索'),
      selectedIndex: 1,
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: ref.read(searchControllerProvider.notifier).setQuery,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: context.tr(en: 'Search notes', zh: '搜索笔记'),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: query.trim().isEmpty
                ? EmptyStateCard(
                    title: context.tr(en: 'Search your notes', zh: '搜索你的笔记'),
                    message: context.tr(
                      en: 'Type a title or content keyword to search locally.',
                      zh: '输入标题或内容关键字，本地快速搜索。',
                    ),
                  )
                : AppAsyncCollectionView(
                    value: results,
                    emptyTitle: context.tr(en: 'No matches', zh: '未找到匹配内容'),
                    emptyMessage: context.tr(
                      en: 'Try a different keyword or create more notes.',
                      zh: '试试其他关键字，或先创建更多笔记。',
                    ),
                    onRetry: () => ref.invalidate(searchControllerProvider),
                    builder: (context, items) {
                      return ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final result = items[index];
                          final chips = result.tagNames.isEmpty
                              ? ''
                              : ' | ${result.tagNames.join(', ')}';
                          final subtitle = result.notebookName == null
                              ? result.snippet
                              : '${result.notebookName}$chips\n${result.snippet}';
                          return NoteListTile(
                            note: result.note,
                            subtitle: subtitle,
                            onTap: () => context.push('/note/${result.note.id}'),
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
