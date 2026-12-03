class OnboardingState {
  const OnboardingState({this.completed = false});

  final bool completed;

  OnboardingState copyWith({bool? completed}) {
    return OnboardingState(completed: completed ?? this.completed);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OnboardingState && other.completed == completed;
  }

  @override
  int get hashCode => completed.hashCode;
}
