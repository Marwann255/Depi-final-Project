class InfoState {
  const InfoState({
    this.isLoading = true,
    this.artifactId,
    this.title = '',
    this.description = '',
    this.period = 'Ancient Egypt',
    this.category = 'Artifact',
    this.dates = 'Ancient Egypt',
    this.photoPath,
    this.score,
    this.isAvailable = false,
  });

  final bool isLoading;
  final int? artifactId;
  final String title;
  final String description;
  final String period;
  final String category;
  final String dates;
  final String? photoPath;
  final double? score;
  final bool isAvailable;

  InfoState copyWith({
    bool? isLoading,
    int? artifactId,
    String? title,
    String? description,
    String? period,
    String? category,
    String? dates,
    String? photoPath,
    double? score,
    bool? isAvailable,
  }) {
    return InfoState(
      isLoading: isLoading ?? this.isLoading,
      artifactId: artifactId ?? this.artifactId,
      title: title ?? this.title,
      description: description ?? this.description,
      period: period ?? this.period,
      category: category ?? this.category,
      dates: dates ?? this.dates,
      photoPath: photoPath ?? this.photoPath,
      score: score ?? this.score,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InfoState &&
        other.isLoading == isLoading &&
        other.artifactId == artifactId &&
        other.title == title &&
        other.description == description &&
        other.period == period &&
        other.category == category &&
        other.dates == dates &&
        other.photoPath == photoPath &&
        other.score == score &&
        other.isAvailable == isAvailable;
  }

  @override
  int get hashCode => Object.hash(
    isLoading,
    artifactId,
    title,
    description,
    period,
    category,
    dates,
    photoPath,
    score,
    isAvailable,
  );
}
