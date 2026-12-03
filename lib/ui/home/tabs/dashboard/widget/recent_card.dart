import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/model/place.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/app_image.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/tap_overlay.dart';

class RecentCard extends StatelessWidget {
  final Place place;
  final VoidCallback? onTap;

  const RecentCard({super.key, required this.place, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: 175,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppImage(place.image),
            Positioned(
              right: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: colors.accentChip,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  place.title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.onAccentChip,
                  ),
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
