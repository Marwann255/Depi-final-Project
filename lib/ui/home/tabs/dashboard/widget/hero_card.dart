import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/app_image.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/tap_overlay.dart';

class HeroCard extends StatelessWidget {
  final VoidCallback? onTap;
  const HeroCard({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      height: 130,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const AppImage('assets/img/nile.jpg'),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Explore more about\nEgypt',
                style: TextStyle(
                  fontFamily: 'BodoniModa',
                  color: colors.onAccentChip,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ),
            TapOverlay(onTap: onTap),
          ],
        ),
      ),
    );
  }
}
