import 'package:flutter/painting.dart';

import '../../../core/color/color_code.dart';

/// Base colours for the scene background (used flat, as a spotlight, or
/// behind an image).
class SceneBackground {
  const SceneBackground(this.name, this.color);

  /// A colour typed in by hand rather than picked from the presets.
  const SceneBackground.custom(this.color) : name = customName;

  static const customName = 'Custom';

  final String name;
  final Color color;

  bool get isCustom => name == customName;

  String get hex => hexCode(color);

  @override
  bool operator ==(Object other) =>
      other is SceneBackground && other.name == name && other.color == color;

  @override
  int get hashCode => Object.hash(name, color);
}

const defaultBackground = SceneBackground('Dusk', Color(0xFF1A1F2B));

const sceneBackgrounds = [
  defaultBackground,
  SceneBackground('Paper', Color(0xFFEDEBE6)),
  SceneBackground('Plum', Color(0xFF2A1F3D)),
  SceneBackground('Sand', Color(0xFFE8DCCB)),
  SceneBackground('Forest', Color(0xFF12352E)),
  SceneBackground('Ink', Color(0xFF0A0A0C)),
];

/// The saved background colour: a preset by [name], else the [hex] typed in.
SceneBackground backgroundFrom(Object? name, Object? hex) {
  for (final s in sceneBackgrounds) {
    if (s.name == name) return s;
  }
  final color = hex is String ? parseColorCode(hex) : null;
  return color == null ? defaultBackground : SceneBackground.custom(color);
}
