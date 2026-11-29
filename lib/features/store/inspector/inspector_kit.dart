import 'package:flutter/material.dart';

import '../../../core/widgets/swatch_button.dart';

/// Small helpers shared by the store set panels.

double numOf(Map<String, dynamic>? m, String key, double fallback) =>
    (m?[key] as num?)?.toDouble() ?? fallback;

Color colorOf(Object? hex, [Color fallback = const Color(0xFFFFFFFF)]) {
  if (hex is! String || !hex.startsWith('#') || hex.length != 7) return fallback;
  final v = int.tryParse(hex.substring(1), radix: 16);
  return v == null ? fallback : Color(0xFF000000 | v);
}

String degrees(double v) => '${v < 0 ? '−' : ''}${v.abs().round()}°';
String percent(double v) => '${(v * 100).round()}%';

/// Colours offered for text, accents and shapes.
const storeColors = <(String, String)>[
  ('White', '#FFFFFF'),
  ('Ink', '#0A1033'),
  ('Lime', '#C8FF3D'),
  ('Cobalt', '#2F62E0'),
  ('Sky', '#8FB0FF'),
  ('Coral', '#FF7A59'),
  ('Sand', '#E8DCCB'),
  ('Black', '#111111'),
];

/// A row of colour swatches; [value] is the chosen hex.
class ColorRow extends StatelessWidget {
  const ColorRow({super.key, required this.value, required this.onPick});

  final Object? value;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Wrap(children: [
      for (final (name, hex) in storeColors)
        SwatchButton(
          color: colorOf(hex),
          label: name,
          size: 22,
          selected: value is String && (value as String).toUpperCase() == hex,
          onTap: () => onPick(hex),
        ),
    ]);
  }
}
