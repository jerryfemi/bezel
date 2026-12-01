import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'icons.dart';

/// (title, description, icon path).
const _features = [
  (
    'App Store screenshots',
    'Lay out a whole store page on one canvas, phones running from one screenshot into the next, '
        'exported at the exact sizes.',
    'M3 5h5v14H3zM10 5h5v14h-5zM17 5h4v14h-4',
  ),
  (
    'Screen recordings, on the screen',
    'Drop in a video and it plays on the device, trimmed and in sync with the timeline.',
    'M4 5h16v14H4zM10 9l5 3-5 3z',
  ),
  (
    'Light and finish',
    'Move the light, add reflections, and pick the device colour.',
    'M12 3v2M12 19v2M5 12H3M21 12h-2M6 6l1.5 1.5M16.5 16.5 18 18M6 18l1.5-1.5M16.5 7.5 18 6'
        'M12 8a4 4 0 100 8 4 4 0 000-8z',
  ),
  (
    'See-through PNGs',
    'Export a still with no background, ready for a slide or a website.',
    'M4 4h7v7H4zM13 13h7v7h-7zM13 4h7v7h-7z',
  ),
  (
    'Any frame size',
    'Story, post, landscape or your own size. The device fits itself to the frame.',
    'M4 7V4h3M17 4h3v3M20 17v3h-3M7 20H4v-3',
  ),
  (
    'Your files stay with you',
    'Projects and media are saved in your browser. Nothing is uploaded anywhere.',
    'M12 3l8 4v5c0 5-3.5 8-8 9-4.5-1-8-4-8-9V7z',
  ),
];

/// Third screen: what else is in the box, in plain words.
class Features extends StatelessComponent {
  const Features({super.key});

  @override
  Component build(BuildContext context) {
    return section(id: 'features', classes: 'features wrap', [
      h2(classes: 'display display-small', [Component.text('Everything a launch post needs.')]),
      div(classes: 'feature-grid', [
        for (final (title, body, icon) in _features)
          div(classes: 'feature', [
            lineIcon(icon),
            div([
              h3([Component.text(title)]),
              p([Component.text(body)]),
            ]),
          ]),
      ]),
    ]);
  }
}
