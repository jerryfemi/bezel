import 'package:flutter/material.dart';

import '../../../app/theme/bezel_type.dart';

/// One line under the add button saying how to use what's in the panel.
class LibraryHint extends StatelessWidget {
  const LibraryHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: BezelType.caption.copyWith(height: 1.45));
}
