import 'dart:convert';

/// Settings sent to the 3D scene. Each mirrors a JSON shape documented in
/// web/scene/bezel_scene.js.

/// `transparent` exports with no background at all (PNG and WebM only).
enum BackgroundStyle { solid, spotlight, image, transparent }

class BackgroundSpec {
  const BackgroundSpec({required this.style, required this.colorHex, this.imageUrl});

  final BackgroundStyle style;
  final String colorHex;
  final String? imageUrl;

  String toJson() => jsonEncode({
        'style': style.name,
        'color': colorHex,
        if (imageUrl != null) 'imageUrl': imageUrl,
      });
}

class LightSpec {
  const LightSpec({required this.angle, required this.intensity, required this.reflections});

  /// Where the light comes from, like a clock face: 0 top, 90 right.
  final double angle;

  /// 0..1.
  final double intensity;
  final bool reflections;

  Map<String, Object> toMap() =>
      {'angle': angle, 'intensity': intensity, 'reflections': reflections};

  factory LightSpec.fromMap(Map<String, dynamic> m) => LightSpec(
        angle: (m['angle'] as num?)?.toDouble() ?? 315,
        intensity: (m['intensity'] as num?)?.toDouble() ?? 0.6,
        reflections: m['reflections'] != false,
      );

  String toJson() => jsonEncode(toMap());
}
