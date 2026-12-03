import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/repository/scanner_repository.dart';
import 'package:pharoh_lense/ui/home/tabs/scanner/cubit/scanner_state.dart';

class ScannerCubit extends Cubit<ScannerState> {
  ScannerCubit(this._repository) : super(const ScannerState());

  final ScannerRepository _repository;

  Future<void> initialize() async {
    if (isClosed) return;
    emit(
      state.copyWith(
        status: ScannerStatus.initializing,
        clearErrorMessage: true,
      ),
    );

    try {
      await _repository.initialize();
      if (isClosed) return;
      emit(state.copyWith(status: ScannerStatus.ready, clearErrorMessage: true));
    } catch (e) {
      debugPrint('Scanner init error: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ScannerStatus.error,
          errorMessage: 'Could not load the recognizer: $e',
        ),
      );
    }
  }

  Future<void> scan(ImageSource source) async {
    if (!state.isReady || state.isBusy || isClosed) return;
    emit(
      state.copyWith(
        status: ScannerStatus.scanning,
        clearActionError: true,
        clearPendingNavigation: true,
      ),
    );

    try {
      final output = await _repository.pickAndRecognize(source);
      if (isClosed) return;
      if (output == null) {
        emit(state.copyWith(status: ScannerStatus.ready));
        return;
      }

      for (final match in output.matches) {
        debugPrint('MATCH id=${match.id} score=${match.score.toStringAsFixed(3)}');
      }

      emit(
        state.copyWith(
          status: ScannerStatus.ready,
          photoPath: output.photoPath,
          results: output.matches,
          pendingNavigationId: output.matches.isNotEmpty
              ? output.matches.first.id
              : null,
          pendingNavigationScore: output.matches.isNotEmpty
              ? output.matches.first.score
              : null,
          pendingNavigationPhotoPath: output.matches.isNotEmpty
              ? output.photoPath
              : null,
        ),
      );
    } catch (e) {
      debugPrint('Scanner error: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ScannerStatus.ready,
          actionError: 'Could not read that photo. Please try again.',
        ),
      );
    }
  }

  Map<String, dynamic>? artifactById(int id) => _repository.getArtifactById(id);

  void consumeNavigation() {
    if (state.pendingNavigationId != null && !isClosed) {
      emit(state.copyWith(clearPendingNavigation: true));
    }
  }

  void clearActionError() {
    if (state.actionError != null && !isClosed) {
      emit(state.copyWith(clearActionError: true));
    }
  }

  @override
  Future<void> close() {
    _repository.dispose();
    return super.close();
  }
}
