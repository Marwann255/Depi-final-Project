import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';

class ScanOverlayWidget extends StatelessWidget {
  const ScanOverlayWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return IgnorePointer(
      child: CustomPaint(
        painter: _OverLayPainter(
          dimColor: colors.scrim,
          borderColor: colors.overlayText,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _OverLayPainter extends CustomPainter {
  const _OverLayPainter({
    required this.dimColor,
    required this.borderColor,
  });

  final Color dimColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.width * .75;
    final window = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: side,
        height: side,
      ),
      const Radius.circular(16),
    );
    final dim = Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addRRect(window),
    );
    canvas.drawPath(dim, Paint()..color = dimColor);
    canvas.drawRRect(
      window,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _OverLayPainter old) =>
      old.dimColor != dimColor || old.borderColor != borderColor;
}
