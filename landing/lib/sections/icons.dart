import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// The glass mark from the app (lib/features/projects/widgets/bezel_mark.dart).
Component bezelMark({String classes = 'mark'}) => RawText(
      '<svg class="$classes" viewBox="0 0 64 64" aria-hidden="true">'
      '<rect width="64" height="64" rx="15" fill="#fff" opacity="0.18"/>'
      '<g stroke="#C8FF3D" stroke-linecap="round" fill="none">'
      '<path d="M14 27h7M11 33h9M14 39h6" stroke-width="2.6"/>'
      '<rect x="27" y="13" width="20" height="38" rx="5.5" stroke-width="3.6" transform="rotate(12 37 32)"/>'
      '</g></svg>',
    );

/// A 24 × 24 line icon drawn from one SVG path.
Component lineIcon(String d) => RawText(
      '<svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" '
      'stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="$d"/></svg>',
    );
