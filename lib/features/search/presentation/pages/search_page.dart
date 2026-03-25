import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
      title: 'Search',
      selectedIndex: 1,
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: ref.read(searchControllerProvider.notifier).setQuery,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search notes',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: query.trim().isEmpty
                ? const EmptyStateCard(
                    title: 'Search your notes',
                    message:
                        'Type a title or content keyword to search locally.',
                  )
                : AppAsyncCollectionView(
                    value: results,
                    emptyTitle: 'No matches',
                    emptyMessage:
                        'Try a different keyword or create more notes.',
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
