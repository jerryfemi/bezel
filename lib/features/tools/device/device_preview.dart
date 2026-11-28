import 'package:flutter/material.dart';

/// A small picture of a device in the Device picker: a render of the real
/// model (made by tool/render_shots), or a drawn phone while it loads.
class DevicePreview extends StatelessWidget {
  const DevicePreview({super.key, required this.thumbUrl, this.height = 80});

  final String thumbUrl;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Image.network(
        thumbUrl,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => _DrawnPhone(height: height * 0.9),
        frameBuilder: (_, child, frame, loaded) => AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: loaded || frame != null ? 1 : 0,
          child: child,
        ),
      ),
    );
  }
}

class _DrawnPhone extends StatelessWidget {
  const _DrawnPhone({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: height * 0.49,
      height: height,
      padding: EdgeInsets.all(height * 0.035),
      decoration: BoxDecoration(
        color: const Color(0xFF3C3C3D),
        borderRadius: BorderRadius.circular(height * 0.14),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height * 0.11),
          color: const Color(0xFF1B2340),
        ),
      ),
    );
  }
}
