import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';

class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BottomAppBar(
      color: colors.primary,
      surfaceTintColor: Colors.transparent,
      shape: const CircularNotchedRectangle(),
      notchMargin: 6,
      height: 62,
      padding: EdgeInsets.zero,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.home_outlined, size: 28, color: colors.onPrimary),
          ),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.alt_route, size: 28, color: colors.onPrimary),
          ),
          const SizedBox(width: 48),
          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.confirmation_number_outlined,
              size: 28,
              color: colors.onPrimary,
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.person_outline, size: 28, color: colors.onPrimary),
          ),
        ],
      ),
    );
  }
}

class ScanButton extends StatelessWidget {
  const ScanButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FloatingActionButton(
      onPressed: () {},
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      elevation: 4,
      shape: const CircleBorder(),
      child: const Icon(Icons.qr_code_scanner, size: 30),
    );
  }
}
