/// Renders the landing page to static HTML at build time (`jaspr build`).
/// Nothing here runs in the visitor's browser: the page is plain HTML and
/// CSS, plus one small script for the live phone (web/js/live_phone.js).
library;

import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import 'app.dart';
import 'main.server.options.dart';

void main() {
  Jaspr.initializeApp(options: defaultServerOptions);

  runApp(Document(
    title: 'Bezel · Screenshots, now in 3D',
    lang: 'en',
    meta: {
      'description':
          'Drop in a screenshot or a screen recording and get it back on a real 3D iPhone, iPad or MacBook. '
          'Motion clips, see-through PNGs and App Store screenshots, in your browser.',
      'theme-color': '#0A2378',
    },
    head: [
      link(rel: 'icon', href: '/favicon.png'),
      meta(attributes: {'property': 'og:title', 'content': 'Bezel · Screenshots, now in 3D'}),
      meta(attributes: {'property': 'og:image', 'content': '/images/land-mac.webp'}),
      link(rel: 'preconnect', href: 'https://fonts.gstatic.com'),
      link(
        rel: 'stylesheet',
        href:
            'https://fonts.googleapis.com/css2?family=Knewave&family=Bricolage+Grotesque:opsz,wght@12..96,800'
            '&family=Inter:wght@400;500;600;700&family=IBM+Plex+Mono:wght@500&display=swap',
      ),
      link(rel: 'stylesheet', href: '/styles.css'),
      link(rel: 'preload', href: '/images/land-mac.webp', as: 'image'),
      script(src: '/js/live_phone.js', defer: true, attributes: {'type': 'module'}),
    ],
    body: const App(),
  ));
}
