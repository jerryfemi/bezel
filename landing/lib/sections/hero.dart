import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../links.dart';
import 'icons.dart';

/// First screen: the name, the promise, and the same app on three devices.
class Hero extends StatelessComponent {
  const Hero({super.key});

  @override
  Component build(BuildContext context) {
    return header(classes: 'hero', [
      nav(classes: 'nav wrap', [
        a(href: '/', classes: 'brand', [
          bezelMark(),
          span(classes: 'wordmark', [Component.text('bezel')]),
        ]),
        div(classes: 'nav-space', []),
        a(href: '#motion', classes: 'nav-link', [Component.text('Motion')]),
        a(href: '#features', classes: 'nav-link', [Component.text('Features')]),
        a(href: studioUrl, classes: 'button button-lime button-small', [Component.text('Open Studio →')]),
      ]),
      h1(classes: 'hero-title', [
        Component.text('Screenshots,'),
        br(),
        Component.text('now in 3D.'),
      ]),
      div(classes: 'hero-devices', [
        div(classes: 'hero-shadow', []),
        img(
          src: '/images/land-mac.webp',
          alt: 'A MacBook Pro showing a finance dashboard',
          classes: 'hero-mac',
          width: 900,
          height: 736,
        ),
        img(
          src: '/images/land-phone.webp',
          alt: 'An iPhone 13 Pro Max showing the same finance app',
          classes: 'hero-phone-a',
          width: 446,
          height: 900,
        ),
        img(
          src: '/images/land-phone2.webp',
          alt: 'An iPhone 13 Pro Max showing a running app',
          classes: 'hero-phone-b',
          width: 451,
          height: 900,
        ),
      ]),
      div(classes: 'hero-cta', [
        p([
          Component.text(
            'Drop in a screenshot or a screen recording. '
            'Get it back on a real iPhone, iPad or MacBook, still or moving.',
          ),
        ]),
        a(href: studioUrl, classes: 'button button-ink', [Component.text('Open Studio →')]),
      ]),
    ]);
  }
}
