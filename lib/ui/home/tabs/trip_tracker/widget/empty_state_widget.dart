import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/widget/custom_trip_button.dart';

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({super.key, required this.onAddTrip});

  final VoidCallback onAddTrip;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.map_outlined,
              size: 140,
              color: context.theme.colorScheme.primary,
            ),
            const SizedBox(height: 40),
            const Text(
              'No Trips Found',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 40),
            CustomTripButton(
              text: 'Add a Trip',
              icon: Icons.add_circle,
              onTap: onAddTrip,
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}
