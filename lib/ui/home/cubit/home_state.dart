class HomeState {
  const HomeState({this.currentIndex = 0});

  final int currentIndex;

  HomeState copyWith({int? currentIndex}) {
    return HomeState(currentIndex: currentIndex ?? this.currentIndex);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HomeState && other.currentIndex == currentIndex;
  }

  @override
  int get hashCode => currentIndex.hashCode;
}
