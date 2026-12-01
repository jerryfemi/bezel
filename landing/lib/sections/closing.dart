import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../links.dart';

/// A short lime band to finish: one line, the button, the footer.
class Closing extends StatelessComponent {
  const Closing({super.key});

  @override
  Component build(BuildContext context) {
    return footer(classes: 'closing', [
      div(classes: 'wrap closing-inner', [
        h2(classes: 'display closing-title', [Component.text('Make it pop.')]),
        a(href: studioUrl, classes: 'button button-ink button-large', [Component.text('Open Studio →')]),
        div(classes: 'footer-row', [
          span(classes: 'wordmark', [Component.text('bezel')]),
          span([Component.text('Works in any browser · your projects stay on your computer')]),
        ]),
      ]),
    ]);
  }
}
