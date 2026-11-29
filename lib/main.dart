import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'app/theme/bezel_metrics.dart';
import 'app/theme/bezel_theme.dart';
import 'app/theme/font_preload.dart';
import 'app/router.dart';
import 'core/widgets/ui_scale.dart';
import 'features/projects/data/project_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // /studio/abc rather than /#/studio/abc
  await Future.wait([ProjectStore.init(), preloadFonts()]);
  runApp(const ProviderScope(child: BezelApp()));
}

class BezelApp extends StatelessWidget {
  const BezelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Bezel',
      debugShowCheckedModeBanner: false,
      theme: buildBezelTheme(),
      // Drawn a little smaller than 1:1, like 80% browser zoom, so the
      // editor feels compact on an ordinary laptop screen.
      builder: (context, child) => UiScale(scale: BezelSpace.uiScale, child: child!),
      routerConfig: appRouter,
    );
  }
}
