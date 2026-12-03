import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/repository/trip_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/cubit/trip_details_state.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/cubit/trip_details_cubit.dart';

class TripDetailsScreen extends StatelessWidget {
  const TripDetailsScreen({
    super.key,
    required this.trip,
    this.repository,
    this.viewModel,
  });

  final TripModel trip;
  final TripRepository? repository;
  final TripDetailsCubit? viewModel;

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
    if (viewModel != null) {
      return BlocProvider<TripDetailsCubit>.value(
        value: viewModel!,
        child: const _TripDetailsView(),
      );
    }

    return BlocProvider<TripDetailsCubit>(
      create: (ctx) =>
          TripDetailsCubit(_resolveRepository(ctx), trip)..watchPlaces(),
      child: const _TripDetailsView(),
    );
  }
}

class _TripDetailsView extends StatelessWidget {
  const _TripDetailsView();

  Future<void> _showAddPlaceDialog(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddPlaceDialog(),
    );

    if (name != null && name.isNotEmpty && context.mounted) {
      await context.read<TripDetailsCubit>().addPlace(name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BlocConsumer<TripDetailsCubit, TripDetailsState>(
      listenWhen: (previous, current) =>
          previous.actionError != current.actionError &&
          current.actionError != null,
      listener: (context, state) {
        final message = state.actionError;
        if (message == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        context.read<TripDetailsCubit>().clearActionError();
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: colors.background,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  _buildTopBar(context),
                  const SizedBox(height: 20),
                  _buildTripCard(state, context),
                  const SizedBox(height: 20),
                  Text(
                    'Places to visit',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(child: _buildPlaces(context, state)),
                ],
              ),
            ),
          ),
          floatingActionButton: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FloatingActionButton(
              onPressed: () => _showAddPlaceDialog(context),
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              shape: const CircleBorder(),
              child: const Icon(Icons.add, size: 32),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: Icon(Icons.arrow_back, color: colors.primary, size: 28),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildTripCard(TripDetailsState state, BuildContext context) {
    final colors = context.colors;
    final percent = state.progressPercent;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 110,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors.goldGradientEnd, colors.goldGradientStart],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: -30,
              top: -30,
              child: _circle(90, colors.onPrimary.withValues(alpha: 0.10)),
            ),
            Positioned(
              right: -20,
              bottom: -35,
              child: _circle(100, colors.onPrimary.withValues(alpha: 0.18)),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          state.trip.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.overlayText,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.success,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Progress   $percent%',
                          style: TextStyle(
                            color: colors.overlayText,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: state.progress,
                      minHeight: 12,
                      backgroundColor: colors.progressTrack,
                      valueColor: AlwaysStoppedAnimation(colors.success),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );

  Widget _buildPlaces(BuildContext context, TripDetailsState state) {
    final colors = context.colors;

    if (state.status == TripDetailsStatus.initial ||
        (state.status == TripDetailsStatus.loading && state.places.isEmpty)) {
      return Center(child: CircularProgressIndicator(color: colors.primary));
    }

    if (state.status == TripDetailsStatus.error && state.places.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              state.errorMessage ?? 'Could not load places.',
              style: TextStyle(color: colors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () =>
                  context.read<TripDetailsCubit>().watchPlaces(),
              child: Text('Retry', style: TextStyle(color: colors.primary)),
            ),
          ],
        ),
      );
    }

    if (state.places.isEmpty) {
      return Center(
        child: Text(
          'No Places Added yet',
          style: TextStyle(
            color: colors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 90),
      itemCount: state.places.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final place = state.places[i];
        return Dismissible(
          key: ValueKey(place.id),
          direction: DismissDirection.endToStart,
          onDismissed: (_) =>
              context.read<TripDetailsCubit>().deletePlace(place),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: colors.error,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.delete, color: colors.onError),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.border),
            ),
            child: ListTile(
              leading: Icon(Icons.place, color: colors.primary),
              title: Text(
                place.name,
                style: TextStyle(
                  color: colors.textPrimary,
                  decoration: place.visited ? TextDecoration.lineThrough : null,
                ),
              ),
              trailing: Checkbox(
                value: place.visited,
                activeColor: colors.success,
                checkColor: colors.onError,
                onChanged: (_) =>
                    context.read<TripDetailsCubit>().toggleVisited(place),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AddPlaceDialog extends StatefulWidget {
  const _AddPlaceDialog();

  @override
  State<_AddPlaceDialog> createState() => _AddPlaceDialogState();
}

class _AddPlaceDialogState extends State<_AddPlaceDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AlertDialog(
      backgroundColor: colors.surfaceElevated,
      title: Text('Add place', style: TextStyle(color: colors.textPrimary)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(context),
        style: TextStyle(color: colors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Place name',
          hintStyle: TextStyle(color: colors.textMuted),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: colors.primary),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: colors.primary),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: colors.textSecondary)),
        ),
        TextButton(
          onPressed: () => _submit(context),
          child: Text('Add', style: TextStyle(color: colors.primary)),
        ),
      ],
    );
  }
}
