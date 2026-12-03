import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/widget/custom_trip_button.dart';

class TripsList extends StatelessWidget {
  const TripsList({
    super.key,
    required this.trips,
    required this.onAddTrip,
    required this.onTapTrip,
    required this.onDeleteTrip,
  });

  final List<TripModel> trips;
  final VoidCallback onAddTrip;
  final ValueChanged<TripModel> onTapTrip;
  final ValueChanged<TripModel> onDeleteTrip;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      itemCount: trips.length + 1,
      itemBuilder: (_, i) {
        if (i == trips.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: CustomTripButton(
              text: 'Add a Trip',
              icon: Icons.add_circle,
              onTap: onAddTrip,
            ),
          );
        }

        final trip = trips[i];
        final subtitleText = trip.totalPlaces > 0
            ? '${trip.visitedPlaces}/${trip.totalPlaces} places visited (${trip.progressPercent}%)'
            : 'No places added yet';

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Dismissible(
            key: ValueKey(trip.id),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => onDeleteTrip(trip),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: colors.error,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.delete, color: colors.onError),
            ),
            child: Card(
              color: colors.surfaceCard,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                onTap: () => onTapTrip(trip),
                leading: Icon(Icons.map, color: colors.primary),
                title: Text(
                  trip.name,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  subtitleText,
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                trailing: Icon(Icons.chevron_right, color: colors.primary),
              ),
            ),
          ),
        );
      },
    );
  }
}
