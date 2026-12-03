import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';

class AppImage extends StatelessWidget {
  final String path;
  const AppImage(this.path, {super.key});

  Widget _fallback(BuildContext context) {
    final colors = context.colors;
    return Container(
      color: colors.imageFallback,
      child: Icon(Icons.image, color: colors.overlayTextSecondary, size: 40),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (ctx, _, _) => _fallback(ctx),
      );
    }
    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (ctx, _, _) => _fallback(ctx),
    );
  }
}
