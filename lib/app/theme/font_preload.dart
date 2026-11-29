import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';

import 'bezel_type.dart';

/// The fonts ship with the app (assets/google_fonts), so nothing is fetched
/// from Google. Loading the interface fonts before the first frame means
/// text never appears in a fallback face and then swaps.
Future<void> preloadFonts() async {
  GoogleFonts.config.allowRuntimeFetching = false;
  final styles = <TextStyle>[
    BezelType.body,
    BezelType.label,
    BezelType.title,
    BezelType.brand,
    BezelType.wordmark,
    BezelType.display,
  ];
  // Touching each style starts its load; wait for them, but never long.
  await GoogleFonts.pendingFonts(styles)
      .timeout(const Duration(milliseconds: 1500), onTimeout: () => const []);
}
