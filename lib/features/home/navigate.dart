import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../projects/state/projects_provider.dart';

/// Moving between Home and the editor by address.
extension BezelNavigation on BuildContext {
  void openProject(String id) => go('/studio/$id');

  Future<void> newProject(WidgetRef ref) async {
    final id = await ref.read(projectsProvider.notifier).create();
    if (mounted) go('/studio/$id');
  }

  /// The editor saves itself as it closes (see EditorPage.deactivate).
  void goHome() => go('/home');
}
