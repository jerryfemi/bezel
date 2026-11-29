import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/bezel_colors.dart';
import '../../app/theme/bezel_metrics.dart';
import '../projects/state/projects_provider.dart';
import 'inspector/store_inspector.dart';
import 'state/store_controller.dart';
import 'widgets/store_bottom_bar.dart';
import 'widgets/store_pill.dart';
import 'widgets/store_top_bar.dart';
import 'widgets/store_view.dart';

/// A store set at /store/<id>: the whole set across the middle, cut lines
/// showing where each screenshot ends, the selection's settings on the
/// right, and adding things along the bottom.
class StorePage extends ConsumerStatefulWidget {
  const StorePage({super.key, required this.projectId});

  final String projectId;

  @override
  ConsumerState<StorePage> createState() => _StorePageState();
}

class _StorePageState extends ConsumerState<StorePage> {
  late final StoreController _controller;

  static const _inspectorWidth = 290.0;
  static const _barHeight = 52.0;

  @override
  void initState() {
    super.initState();
    final projects = ref.read(projectsProvider.notifier);
    _controller = StoreController(widget.projectId, onSaved: projects.refresh);
  }

  @override
  void dispose() {
    // Save with a last thumbnail while the view is still there.
    _controller.save();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const e = BezelSpace.edge;
    return Scaffold(
      backgroundColor: BezelColors.canvas,
      body: Stack(children: [
        Positioned(
          left: e,
          right: _inspectorWidth + e * 2,
          top: 60,
          bottom: _barHeight + e * 2,
          child: StoreView(controller: _controller),
        ),
        Positioned(top: e, left: e, child: StorePill(controller: _controller)),
        Positioned(top: e, right: e, child: StoreTopBar(controller: _controller)),
        Positioned(
          top: 60,
          right: e,
          bottom: _barHeight + e * 2,
          width: _inspectorWidth,
          child: Align(alignment: Alignment.topCenter, child: StoreInspector(controller: _controller)),
        ),
        Positioned(
          left: e,
          right: e,
          bottom: e,
          height: _barHeight,
          child: StoreBottomBar(controller: _controller),
        ),
      ]),
    );
  }
}
