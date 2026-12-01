import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

const _points = [
  'Keyframes for turn, tilt and zoom, with smooth easing.',
  'Captions in four typefaces, music and sound, with fades.',
  'MP4, WebM or GIF, up to 4K and 60 fps.',
];

/// (track name, bar width, bar colour, bar outline): the editor's timeline in miniature.
const _tracks = [
  ('Captions', '46%', '#5B3E12', '#E9A83B'),
  ('Screen', '100%', '#0F3B38', '#3CC4B5'),
  ('Motion', '64%', '#1A2A55', '#8FB0FF'),
  ('Music', '100%', '#173A24', '#52C77E'),
];

/// Second screen: the device moving, over the editor's timeline. The phone
/// is a picture until web/js/live_phone.js swaps in the real 3D model.
class Motion extends StatelessComponent {
  const Motion({super.key});

  @override
  Component build(BuildContext context) {
    return section(id: 'motion', classes: 'motion wrap', [
      div(classes: 'motion-copy', [
        h2(classes: 'display', [
          Component.text('Make it '),
          span(classes: 'blue', [Component.text('move.')]),
        ]),
        p(classes: 'lead', [
          Component.text(
            'Turn, tilt and zoom the device on a timeline. '
            'Your screen recording plays on its screen, with captions and music on top.',
          ),
        ]),
        ul(classes: 'points', [
          for (final point in _points) li([Component.text(point)]),
        ]),
      ]),
      div(classes: 'motion-stage', [
        div(classes: 'motion-glow', []),
        div(classes: 'live-phone', attributes: {'data-live-phone': ''}, [
          img(
            src: '/images/land-phone2.webp',
            alt: 'An iPhone turning, with a running app on its screen',
            classes: 'live-phone-still',
            width: 451,
            height: 900,
          ),
        ]),
        div(classes: 'timeline', [
          div(classes: 'timeline-time', [
            span(classes: 'timeline-now', [Component.text('0:03.1')]),
            Component.text(' / 0:12.0'),
          ]),
          for (final (name, width, fill, line) in _tracks)
            div(classes: 'track', [
              span(classes: 'track-name', [Component.text(name)]),
              div(classes: 'track-lane', [
                span(
                  classes: 'track-bar',
                  attributes: {'style': 'width:$width;background:$fill;border-color:$line'},
                  [],
                ),
              ]),
            ]),
        ]),
      ]),
    ]);
  }
}
