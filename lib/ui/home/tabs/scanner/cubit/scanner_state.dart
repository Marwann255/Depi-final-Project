import 'package:flutter/foundation.dart';
import 'package:pharoh_lense/core/service/recognizer.dart';

enum ScannerStatus { initializing, ready, scanning, error }

class ScannerState {
  const ScannerState({
    this.status = ScannerStatus.initializing,
    this.photoPath,
    this.results = const [],
    this.errorMessage,
    this.actionError,
    this.pendingNavigationId,
    this.pendingNavigationScore,
    this.pendingNavigationPhotoPath,
  });

  final ScannerStatus status;
  final String? photoPath;
  final List<RecMatch> results;
  final String? errorMessage;
  final String? actionError;
  final int? pendingNavigationId;
  final double? pendingNavigationScore;
  final String? pendingNavigationPhotoPath;

  bool get isReady => status != ScannerStatus.initializing && errorMessage == null;
  bool get isBusy => status == ScannerStatus.scanning;

  ScannerState copyWith({
    ScannerStatus? status,
    String? photoPath,
    List<RecMatch>? results,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? actionError,
    bool clearActionError = false,
    int? pendingNavigationId,
    double? pendingNavigationScore,
    String? pendingNavigationPhotoPath,
    bool clearPendingNavigation = false,
  }) {
    return ScannerState(
      status: status ?? this.status,
      photoPath: photoPath ?? this.photoPath,
      results: results ?? this.results,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
      pendingNavigationId: clearPendingNavigation
          ? null
          : (pendingNavigationId ?? this.pendingNavigationId),
      pendingNavigationScore: clearPendingNavigation
          ? null
          : (pendingNavigationScore ?? this.pendingNavigationScore),
      pendingNavigationPhotoPath: clearPendingNavigation
          ? null
          : (pendingNavigationPhotoPath ?? this.pendingNavigationPhotoPath),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ScannerState &&
        other.status == status &&
        other.photoPath == photoPath &&
        listEquals(other.results, results) &&
        other.errorMessage == errorMessage &&
        other.actionError == actionError &&
        other.pendingNavigationId == pendingNavigationId &&
        other.pendingNavigationScore == pendingNavigationScore &&
        other.pendingNavigationPhotoPath == pendingNavigationPhotoPath;
  }

  @override
  int get hashCode => Object.hash(
    status,
    photoPath,
    Object.hashAll(results),
    errorMessage,
    actionError,
    pendingNavigationId,
    pendingNavigationScore,
    pendingNavigationPhotoPath,
  );
}
