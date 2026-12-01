import 'dart:ui';

/// Reads a colour typed by hand. Accepts:
///   #RGB, #RRGGBB, #AARRGGBB (ARGB, like Flutter's Color), 0xAARRGGBB,
///   rgb(28, 79, 216), rgba(28, 79, 216, 1), or just 28, 79, 216.
/// The # is optional. Returns null when it can't make sense of [input].
Color? parseColorCode(String input) {
  final text = input.trim().toLowerCase();
  if (text.isEmpty) return null;
  return _fromChannels(text) ?? _fromHex(text);
}

/// '#1C4FD8' for [color] (alpha left out).
String hexCode(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

Color? _fromHex(String text) {
  var hex = text;
  if (hex.startsWith('#')) {
    hex = hex.substring(1);
  } else if (hex.startsWith('0x')) {
    hex = hex.substring(2);
  }
  if (!RegExp(r'^[0-9a-f]+$').hasMatch(hex)) return null;
  switch (hex.length) {
    case 3: // #RGB → #RRGGBB
      hex = hex.split('').map((c) => '$c$c').join();
      return Color(0xFF000000 | int.parse(hex, radix: 16));
    case 6:
      return Color(0xFF000000 | int.parse(hex, radix: 16));
    case 8: // AARRGGBB
      return Color(int.parse(hex, radix: 16));
  }
  return null;
}

Color? _fromChannels(String text) {
  final body = RegExp(r'^rgba?\((.*)\)$').firstMatch(text)?.group(1) ?? text;
  final parts = body.split(RegExp(r'[\s,]+')).where((p) => p.isNotEmpty).toList();
  if (parts.length != 3 && parts.length != 4) return null;
  // A bare "abc" or "1c4fd8" is hex, not channels.
  if (!parts.every((p) => RegExp(r'^\d+(\.\d+)?%?$').hasMatch(p))) return null;
  int channel(String p) => p.endsWith('%')
      ? (double.parse(p.substring(0, p.length - 1)) * 2.55).round()
      : double.parse(p).round();
  final rgb = parts.take(3).map(channel).toList();
  if (rgb.any((v) => v < 0 || v > 255)) return null;
  var alpha = 255;
  if (parts.length == 4) {
    final a = parts[3];
    final v = a.endsWith('%') ? double.parse(a.substring(0, a.length - 1)) / 100 : double.parse(a);
    alpha = ((v > 1 ? v / 255 : v).clamp(0.0, 1.0) * 255).round();
  }
  return Color.fromARGB(alpha, rgb[0], rgb[1], rgb[2]);
}
