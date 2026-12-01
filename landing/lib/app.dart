import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'sections/closing.dart';
import 'sections/features.dart';
import 'sections/hero.dart';
import 'sections/motion.dart';

/// The whole landing page: hero, motion, features, and a short close.
/// Kept short on purpose: most visitors decide in the first screen.
class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) {
    return div(classes: 'page', [
      const Hero(),
      main_([
        const Motion(),
        const Features(),
      ]),
      const Closing(),
    ]);
  }
}
