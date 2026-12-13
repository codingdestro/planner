import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/log/presentation/log_screen.dart';
import '../../features/notes/presentation/note_editor_screen.dart';
import '../../features/notes/presentation/notes_screen.dart';
import '../../features/planner/presentation/planner_screen.dart';
import '../../features/planner/presentation/task_form_screen.dart';
import '../../features/stats/presentation/stats_screen.dart';
import '../../features/tags/presentation/manage_tags_screen.dart';
import '../theme/app_palette.dart';

class _AppShell extends StatefulWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int get _currentIndex => widget.navigationShell.currentIndex;

  void _goBranch(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: palette.hairlineSoft)),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _goBranch,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.task_alt_outlined),
              selectedIcon: Icon(Icons.task_alt),
              label: 'Tasks',
            ),
            NavigationDestination(
              icon: Icon(Icons.description_outlined),
              selectedIcon: Icon(Icons.description),
              label: 'Notes',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'Logs',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Stats',
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class AppRouter {
  static GoRouter createRouter() => GoRouter(
    initialLocation: '/tasks',
    routes: [
      GoRoute(
        path: '/task/new',
        name: 'task-new',
        builder: (context, state) => const TaskFormScreen(),
      ),
      GoRoute(
        path: '/task/:id/edit',
        name: 'task-edit',
        builder: (context, state) =>
            TaskFormScreen(args: state.extra as TaskFormArgs?),
      ),
      GoRoute(
        path: '/note/new',
        name: 'note-new',
        builder: (context, state) => const NoteEditorScreen(),
      ),
      GoRoute(
        path: '/tags',
        name: 'tags',
        builder: (context, state) => const ManageTagsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tasks',
                name: 'tasks',
                builder: (context, state) => const PlannerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notes',
                name: 'notes',
                builder: (context, state) => const NotesScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: 'note-detail',
                    builder: (context, state) => NoteDetailScreen(
                      noteId: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/logs',
                name: 'logs',
                builder: (context, state) => const LogScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stats',
                name: 'stats',
                builder: (context, state) => const StatsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
