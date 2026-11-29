import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../features/editor/editor_page.dart';
import '../features/home/home_page.dart';
import '../features/store/store_page.dart';

/// The app's addresses:
///   /home          the projects grid
///   /studio/<id>   the editor, on one project
///   /store/<id>    a set of App Store / Google Play screenshots
/// `/` goes to Home until the landing page is built.
final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(path: '/', redirect: (_, _) => '/home'),
    GoRoute(path: '/home', builder: (_, _) => const HomePage()),
    GoRoute(
      path: '/studio/:id',
      // A different project is a fresh editor (and a fresh 3D view).
      pageBuilder: (_, state) => NoTransitionPage(
        key: ValueKey(state.pathParameters['id']),
        child: const EditorPage(),
      ),
    ),
    GoRoute(
      path: '/store/:id',
      pageBuilder: (_, state) => NoTransitionPage(
        key: ValueKey('store-${state.pathParameters['id']}'),
        child: StorePage(projectId: state.pathParameters['id']!),
      ),
    ),
  ],
);
