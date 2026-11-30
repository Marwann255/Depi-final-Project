import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart';
import 'package:pharoh_lense/core/theme/app_colors.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/cubit/trip_details_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/cubit/trip_details_state.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/model/trip_model.dart';
import 'package:pharoh_lense/ui/home/tabs/trip_tracker/repository/trip_repository.dart';

class TripDetailsScreen extends StatelessWidget {
  const TripDetailsScreen({
    super.key,
    required this.trip,
    this.repository,
    this.cubit,
  });

  final TripModel trip;
  final TripRepository? repository;
  final TripDetailsCubit? cubit;

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider.value(value: cubit!, child: const _TripDetailsView());
    }

    return BlocProvider(
      create: (_) =>
          TripDetailsCubit(repository ?? FirestoreTripRepository(), trip)
            ..watchPlaces(),
      child: const _TripDetailsView(),
    );
  }
}

class _TripDetailsView extends StatelessWidget {
  const _TripDetailsView();

  // static const Color _kGold = Color(0xFFD4AF37);
  // static const Color _kGoldDark = Color(0xFFB8942A);
  // static const Color _kGreen = Color(0xFF6DBE45);
  static const Color _kCardBg = Color(0xFF241F1D);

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
          backgroundColor: context.theme.colorScheme.surface,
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
                  const Text(
                    'Places to visit',
                    style: TextStyle(
                      color: Colors.white70,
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
              backgroundColor: context.theme.colorScheme.primary,
              shape: const CircleBorder(),
              child: const Icon(Icons.add, color: Colors.black, size: 32),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.maybePop(context),
          child: Icon(
            Icons.arrow_back,
            color: context.theme.colorScheme.primary,
            size: 28,
          ),
        ),
      ],
    );
  }

  Widget _buildTripCard(TripDetailsState state, BuildContext context) {
    final percent = state.progressPercent;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 110,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              context.theme.colorScheme.primary,
              context.theme.colorScheme.secondary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: -30,
              top: -30,
              child: _circle(90, Colors.black.withValues(alpha: 0.10)),
            ),
            Positioned(
              right: -20,
              bottom: -35,
              child: _circle(100, Colors.black.withValues(alpha: 0.18)),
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
                          style: const TextStyle(
                            color: Colors.white,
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
                          color: AppColors.greenColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Progress   $percent%',
                          style: const TextStyle(
                            color: Colors.white,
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
                      backgroundColor: const Color(0xFF1E1A18),
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.greenColor,
                      ),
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
    if (state.status == TripDetailsStatus.initial ||
        (state.status == TripDetailsStatus.loading && state.places.isEmpty)) {
      return Center(
        child: CircularProgressIndicator(
          color: context.theme.colorScheme.primary,
        ),
      );
    }

    if (state.status == TripDetailsStatus.error && state.places.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              state.errorMessage ?? 'Could not load places.',
              style: const TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.read<TripDetailsCubit>().watchPlaces(),
              child: Text(
                'Retry',
                style: TextStyle(color: context.theme.colorScheme.primary),
              ),
            ),
          ],
        ),
      );
    }

    if (state.places.isEmpty) {
      return const Center(
        child: Text(
          'No Places Added yet',
          style: TextStyle(
            color: Colors.white,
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
              color: Colors.red.shade700,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: _kCardBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              leading: Icon(
                Icons.place,
                color: context.theme.colorScheme.primary,
              ),
              title: Text(
                place.name,
                style: TextStyle(
                  color: Colors.white,
                  decoration: place.visited ? TextDecoration.lineThrough : null,
                ),
              ),
              trailing: Checkbox(
                value: place.visited,
                activeColor: AppColors.greenColor,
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
    return AlertDialog(
      backgroundColor: _TripDetailsView._kCardBg,
      title: const Text('Add place', style: TextStyle(color: Colors.white)),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(context),
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Place name',
          hintStyle: TextStyle(color: Colors.white54),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: context.theme.colorScheme.primary),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: context.theme.colorScheme.primary),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
        ),
        TextButton(
          onPressed: () => _submit(context),
          child: Text(
            'Add',
            style: TextStyle(color: context.theme.colorScheme.primary),
          ),
        ),
      ],
    );
  }
}
