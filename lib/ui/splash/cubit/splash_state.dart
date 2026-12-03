enum SplashStatus { initial, loading, ready }

enum SplashDestination { none, onboarding, home }

class SplashState {
  const SplashState({
    this.status = SplashStatus.initial,
    this.destination = SplashDestination.none,
  });

  final SplashStatus status;
  final SplashDestination destination;

  SplashState copyWith({
    SplashStatus? status,
    SplashDestination? destination,
  }) {
    return SplashState(
      status: status ?? this.status,
      destination: destination ?? this.destination,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SplashState &&
        other.status == status &&
        other.destination == destination;
  }

  @override
  int get hashCode => Object.hash(status, destination);
}
