import 'package:go_router/go_router.dart';

import '../../features/notebooks/presentation/pages/notebooks_page.dart';
import '../../features/notes/presentation/pages/note_editor_page.dart';
import '../../features/notes/presentation/pages/notes_page.dart';
import '../../features/notes/presentation/pages/trash_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    routes: <GoRoute>[
      GoRoute(
        path: '/',
        builder: (context, state) => const NotesPage(),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchPage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/notebooks',
        builder: (context, state) => const NotebooksPage(),
      ),
      GoRoute(
        path: '/trash',
        builder: (context, state) => const TrashPage(),
      ),
      GoRoute(
        path: '/note/:noteId',
        builder: (context, state) {
          final noteId = state.pathParameters['noteId']!;
          return NoteEditorPage(noteId: noteId);
        },
      ),
    ],
  );
}
