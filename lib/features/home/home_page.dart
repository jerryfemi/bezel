import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/bezel_colors.dart';
import '../../app/theme/bezel_type.dart';
import '../projects/data/project_store.dart';
import '../projects/state/projects_provider.dart';
import 'home_header.dart';
import 'navigate.dart';
import 'prefetch_devices.dart';
import 'project_card.dart';
import 'start_with_card.dart';

/// Home: the cobalt header with New project, then every saved project as a
/// card, newest first.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const _cardWidth = 300.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectsProvider).projects;
    prefetchDevices(projects);
    return Material(
      color: BezelColors.canvas,
      child: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: HomeHeader(onNewProject: () => context.newProject(ref))),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(40, 34, 40, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Start with', style: BezelType.title.copyWith(fontSize: 16)),
              const SizedBox(height: 16),
              const StartWithCard(),
            ]),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(40, 34, 40, 16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Text('Recent', style: BezelType.title.copyWith(fontSize: 16)),
              const SizedBox(width: 10),
              Text(
                ProjectStore.available
                    ? 'Saved in this browser'
                    : 'This browser is blocking storage, so projects won\'t be kept',
                style: BezelType.caption,
              ),
            ]),
          ),
        ),
        if (projects.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(40, 0, 40, 48),
              child: Container(
                height: 160,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: BezelColors.stroke),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('No projects yet', style: BezelType.title),
                  const SizedBox(height: 6),
                  Text('Start one with New project, or make a store set above.', style: BezelType.caption),
                ]),
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(40, 0, 40, 48),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: _cardWidth,
              mainAxisSpacing: 24,
              crossAxisSpacing: 20,
              childAspectRatio: 1.05,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) => ProjectCard(
                key: ValueKey(projects[i].id),
                doc: projects[i],
                onOpen: () => context.openProject(projects[i].id),
              ),
              childCount: projects.length,
            ),
          ),
        ),
      ]),
    );
  }
}
