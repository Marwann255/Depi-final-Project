import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/auth/repository/auth_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/profile/repository/profile_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/repository/scanner_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/scanner_state.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/scanner_cubit.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/widgets/photo_box.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/widgets/result_view.dart';

class ScannerScreen extends StatelessWidget {
  const ScannerScreen({
    super.key,
    this.repository,
    this.viewModel,
  });

  final ScannerRepository? repository;
  final ScannerCubit? viewModel;

  ScannerRepository _resolveRepository(BuildContext context) {
    if (repository != null) return repository!;
    ProfileRepository? profileRepo;
    try {
      profileRepo = context.read<ProfileRepository>();
    } catch (_) {
      try {
        profileRepo = FirestoreProfileRepository(
          authRepository: context.read<AuthRepository>(),
        );
      } catch (_) {
        profileRepo = null;
      }
    }
    return LocalScannerRepository(profileRepository: profileRepo);
  }

  @override
  Widget build(BuildContext context) {
    if (viewModel != null) {
      return BlocProvider<ScannerCubit>.value(
        value: viewModel!,
        child: const _ScannerView(),
      );
    }

    return BlocProvider<ScannerCubit>(
      create: (ctx) =>
          ScannerCubit(_resolveRepository(ctx))..initialize(),
      child: const _ScannerView(),
    );
  }
}

class _ScannerView extends StatelessWidget {
  const _ScannerView();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BlocConsumer<ScannerCubit, ScannerState>(
      listener: (context, state) {
        if (state.actionError != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.actionError!)));
          context.read<ScannerCubit>().clearActionError();
        }
        if (state.pendingNavigationId != null) {
          final id = state.pendingNavigationId!;
          final score = state.pendingNavigationScore;
          final photoPath = state.pendingNavigationPhotoPath;
          context.read<ScannerCubit>().consumeNavigation();
          Navigator.pushNamed(
            context,
            RouteName.info,
            arguments: {
              'id': id,
              'score': score,
              'photoPath': photoPath,
            },
          );
        }
      },
      builder: (context, state) {
        final vm = context.read<ScannerCubit>();

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppBar(
            backgroundColor: colors.surface,
            foregroundColor: colors.primary,
            title: Text(
              'Scan with camera',
              style: TextStyle(color: colors.primary),
            ),
          ),
          body: state.status == ScannerStatus.initializing
              ? Center(child: CircularProgressIndicator(color: colors.primary))
              : state.status == ScannerStatus.error
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      state.errorMessage ?? 'Could not initialize scanner.',
                      style: TextStyle(color: colors.textPrimary),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    PhotoBox(photoPath: state.photoPath),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: state.isBusy
                          ? null
                          : () => vm.scan(ImageSource.camera),
                      icon: state.isBusy
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.onPrimary,
                              ),
                            )
                          : const Icon(Icons.photo_camera, size: 24),
                      label: Text(
                        state.isBusy
                            ? 'Working...'
                            : (state.photoPath == null
                                  ? 'Open camera'
                                  : 'Scan again'),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: state.isBusy
                          ? null
                          : () => vm.scan(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 20),
                      label: const Text('Choose from gallery'),
                    ),
                    const SizedBox(height: 16),
                    ResultView(
                      results: state.results,
                      artifactLookup: vm.artifactById,
                    ),
                  ],
                ),
        );
      },
    );
  }
}
