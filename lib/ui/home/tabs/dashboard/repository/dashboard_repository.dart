import 'package:pharoh_lense/ui/home/tabs/dashboard/model/place.dart';

abstract class DashboardRepository {
  List<Place> getRecentPlaces();
  List<Place> getRecommendedPlaces();
}

class LocalDashboardRepository implements DashboardRepository {
  const LocalDashboardRepository();

  @override
  List<Place> getRecentPlaces() => const [
    Place(
      title: 'Pyramids of Giza',
      description:
          'Explore the Great Pyramid of Khufu, the Sphinx, and the Giza Plateau.',
      image: 'assets/img/pyramids.jpg',
    ),
    Place(
      title: 'Grand Egyptian Museum',
      description:
          'Home to the complete Tutankhamun collection and monumental statues.',
      image: 'assets/img/gem.jpg',
    ),
  ];

  @override
  List<Place> getRecommendedPlaces() => const [
    Place(
      title: 'Pyramids of Giza',
      description:
          'Old Kingdom royal necropolis featuring the Great Pyramid and the Great Sphinx.',
      image: 'assets/img/pyramids.jpg',
    ),
    Place(
      title: 'Grand Egyptian Museum',
      description:
          'Discover thousands of ancient Egyptian artifacts overlooking the Giza Plateau.',
      image: 'assets/img/gem.jpg',
    ),
    Place(
      title: 'Nile River',
      description:
          'See Cairo from the water and discover the river at the heart of Egyptian life.',
      image: 'assets/img/nile.jpg',
    ),
    Place(
      title: 'Pharaoh Mummy',
      description:
          'Learn about royal mummification and the beliefs surrounding the afterlife.',
      image: 'assets/img/pharaoh mummy in Egyptian 1.png',
    ),
    Place(
      title: 'Egyptian Heritage',
      description:
          'Explore a glimpse of Egypt’s rich ancient history and cultural landmarks.',
      image: 'assets/img/liltelpr.jpg',
    ),
  ];
}
