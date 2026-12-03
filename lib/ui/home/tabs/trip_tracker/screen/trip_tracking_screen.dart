import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/repository/trip_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/screen/trip_details_screen.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/cubit/trips_state.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/cubit/trips_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/widget/create_trip_bottom_sheet.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/widget/custom_trip_button.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/widget/empty_state_widget.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/widget/trips_list.dart';

class TripTrackingScreen extends StatelessWidget {
  const TripTrackingScreen({super.key, this.repository, this.viewModel});

  final TripRepository? repository;
  final TripsCubit? viewModel;

  TripRepository _resolveRepository(BuildContext context) {
    if (repository != null) return repository!;
    try {
      return context.read<TripRepository>();
    } catch (_) {
      AuthRepository authRepo;
      try {
        authRepo = context.read<AuthRepository>();
      } catch (_) {
        authRepo = FirebaseAuthRepository();
      }
      return FirestoreTripRepository(authRepository: authRepo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = _resolveRepository(context);

    if (viewModel != null) {
      return BlocProvider<TripsCubit>.value(
        value: viewModel!,
        child: _TripTrackingView(repository: repo),
      );
    }

    return BlocProvider<TripsCubit>(
      create: (_) => TripsCubit(repo)..watchTrips(),
      child: _TripTrackingView(repository: repo),
    );
  }
}

class _TripTrackingView extends StatelessWidget {
  const _TripTrackingView({required this.repository});

  final TripRepository repository;

  Future<void> _handleAddTrip(BuildContext context) async {
    final name = await showCreateTripSheet(context);
    if (name != null && context.mounted) {
      final created = await context.read<TripsCubit>().createTrip(name);
      if (created != null && context.mounted) {
        _openTripDetails(context, created);
      }
    }
  }

  void _openTripDetails(BuildContext context, TripModel trip) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripDetailsScreen(trip: trip, repository: repository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Trip Tracker'),
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        elevation: 0,
      ),
      body: SafeArea(
        child: BlocConsumer<TripsCubit, TripsState>(
          listenWhen: (previous, current) =>
              previous.actionError != current.actionError &&
              current.actionError != null,
          listener: (context, state) {
            final message = state.actionError;
            if (message == null) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));
            context.read<TripsCubit>().clearActionError();
          },
          builder: (context, state) {
            if (state.status == TripsStatus.initial ||
                (state.status == TripsStatus.loading && state.trips.isEmpty)) {
              return Center(
                child: CircularProgressIndicator(color: colors.primary),
              );
            }

            if (state.status == TripsStatus.error && state.trips.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cloud_off, size: 64, color: colors.primary),
                      const SizedBox(height: 16),
                      Text(
                        state.errorMessage ?? 'Could not load trips.',
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      CustomTripButton(
                        text: 'Retry',
                        icon: Icons.refresh,
                        onTap: () =>
                            context.read<TripsCubit>().watchTrips(),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state.trips.isEmpty) {
              return EmptyStateWidget(onAddTrip: () => _handleAddTrip(context));
            }

            return TripsList(
              trips: state.trips,
              onAddTrip: () => _handleAddTrip(context),
              onTapTrip: (trip) => _openTripDetails(context, trip),
              onDeleteTrip: (trip) =>
                  context.read<TripsCubit>().deleteTrip(trip.id),
            );
          },
        ),
      ),
    );
  }
}
