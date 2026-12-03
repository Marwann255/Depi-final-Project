import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/app_image.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/tap_overlay.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';

class ActiveTripCard extends StatelessWidget {
  const ActiveTripCard({super.key, this.trip, this.onTap});

  final TripModel? trip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasTrip = trip != null;
    final title = hasTrip ? trip!.name : 'Start Your Egypt Trip';
    final subtitle = hasTrip
        ? '${trip!.visitedPlaces}/${trip!.totalPlaces} places visited (${trip!.progressPercent}%)'
        : 'Tap to plan sites in Trip Tracker';
    final badgeLabel = hasTrip
        ? (trip!.progressPercent >= 100 ? 'Completed' : 'In Progress')
        : 'Plan Now';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: SizedBox(
        width: double.infinity,
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.headerGradientEnd, colors.headerGradientStart],
              ),
            ),
            child: Stack(
              children: [
                const Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FractionallySizedBox(
                      widthFactor: 0.7,
                      heightFactor: 1,
                      child: AppImage('assets/img/liltelpr.jpg'),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Active Trips',
                              style: TextStyle(
                                color: colors.overlayTextSecondary,
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.overlayText,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: colors.overlayText,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: colors.accentChip,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                badgeLabel,
                                style: TextStyle(
                                  fontSize: 9,
                                  color: colors.onAccentChip,
                                ),
                              ),
                              const SizedBox(width: 5),
                              CircleAvatar(
                                radius: 3,
                                backgroundColor: hasTrip
                                    ? colors.success
                                    : colors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TapOverlay(onTap: onTap),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
