class Place {
  final String title;
  final String description;
  final String image;

  const Place({
    required this.title,
    required this.image,
    this.description = '',
  });
}
