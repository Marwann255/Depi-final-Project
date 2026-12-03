import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/info_state.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/info_cubit.dart';

class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key, this.viewModel});

  final InfoCubit? viewModel;

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  late final InfoCubit _viewModel = widget.viewModel ?? InfoCubit();
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      _loaded = true;
      if (widget.viewModel == null) {
        final args = ModalRoute.of(context)?.settings.arguments;
        _viewModel.loadFromArguments(args);
      }
    }
  }

  @override
  void dispose() {
    if (widget.viewModel == null) {
      _viewModel.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<InfoCubit>.value(
      value: _viewModel,
      child: const _InfoView(),
    );
  }
}

class _InfoView extends StatelessWidget {
  const _InfoView();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BlocBuilder<InfoCubit, InfoState>(
      builder: (context, state) {
        if (state.isLoading) {
          return Scaffold(
            backgroundColor: colors.background,
            appBar: AppBar(title: const Text('Artifact info')),
            body: Center(
              child: CircularProgressIndicator(color: colors.primary),
            ),
          );
        }

        if (!state.isAvailable) {
          return Scaffold(
            backgroundColor: colors.background,
            appBar: AppBar(
              backgroundColor: colors.surface,
              foregroundColor: colors.primary,
              title: const Text('Artifact info'),
            ),
            body: Center(
              child: Text(
                'Artifact information is unavailable.',
                style: TextStyle(color: colors.textPrimary),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppBar(
            backgroundColor: colors.surface,
            foregroundColor: colors.primary,
            title: Text(
              'Artifact information',
              style: TextStyle(color: colors.primary),
            ),
            actions: [
              IconButton(
                tooltip: 'Home',
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  RouteName.home,
                  (_) => false,
                ),
                icon: const Icon(Icons.home_outlined),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: state.photoPath == null
                    ? Container(
                        color: colors.surfaceCard,
                        width: double.infinity,
                        child: Icon(
                          Icons.museum_outlined,
                          size: 64,
                          color: colors.primary,
                        ),
                      )
                    : Image.file(
                        File(state.photoPath!),
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Text(
                          state.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        state.description,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 14,
                          height: 1.35,
                        ),
                      ),
                      if (state.score != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Match confidence ${(state.score! * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _InfoChip(label: 'Period', value: state.period),
                          const SizedBox(width: 8),
                          _InfoChip(label: 'Category', value: state.category),
                          const SizedBox(width: 8),
                          _InfoChip(label: 'Date', value: state.dates),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(
                            context,
                            RouteName.chatbot,
                            arguments: {
                              'id': state.artifactId,
                              'title': state.title,
                              'score': state.score,
                            },
                          ),
                          icon: const Icon(Icons.smart_toy_outlined),
                          label: const Text('Ask Your Tour Guide'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.accentSurface,
                            foregroundColor: colors.onAccentSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () => Navigator.pushNamedAndRemoveUntil(
                            context,
                            RouteName.home,
                            (_) => false,
                          ),
                          child: Text(
                            'Continue to Home',
                            style: TextStyle(color: colors.primary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: colors.surfaceCard,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.primary, fontSize: 10),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.textPrimary, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
