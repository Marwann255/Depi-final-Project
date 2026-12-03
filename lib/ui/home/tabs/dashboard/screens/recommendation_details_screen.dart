import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/utils/buildcontext_extensions.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/model/place.dart';
import 'package:pharoh_lense/ui/home/tabs/dashboard/widget/app_image.dart';

class RecommendationDetailsScreen extends StatelessWidget {
  const RecommendationDetailsScreen({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final facts = _factsFor(place.title);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        title: const Text('Explore recommendation'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SizedBox(
            height: 250,
            width: double.infinity,
            child: AppImage(place.image),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.title,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  place.description,
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Quick facts',
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ...facts.map(
                  (fact) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _FactCard(title: fact.$1, detail: fact.$2),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      RouteName.chatbot,
                      arguments: {'title': place.title},
                    ),
                    icon: const Icon(Icons.smart_toy_outlined),
                    label: const Text('Ask the chatbot'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<(String, String)> _factsFor(String title) {
    if (title == 'Pyramids of Giza') {
      return const [
        ('Location', 'Giza Plateau, on the west bank of the Nile'),
        ('Highlights', 'Great Pyramid of Khufu, Pyramid of Khafre, and the Great Sphinx'),
        ('Best for', 'Ancient architecture, archaeology, and panoramic desert views'),
      ];
    }
    if (title == 'Grand Egyptian Museum') {
      return const [
        ('Location', 'Near the Giza Plateau, west of Cairo'),
        ('Highlights', 'Tutankhamun collection and monumental ancient Egyptian statues'),
        ('Best for', 'Ancient Egyptian artifacts, history, and museum collections'),
      ];
    }
    if (title == 'Nile River') {
      return const [
        ('Location', 'Flows through Cairo and the length of Egypt'),
        ('Highlights', 'River views, felucca sailing, and riverside landmarks'),
        ('Best for', 'Relaxed boat trips and seeing Cairo from a new perspective'),
      ];
    }
    if (title == 'Pharaoh Mummy') {
      return const [
        ('Location', 'Ancient Egyptian collections in Cairo’s museums'),
        ('Highlights', 'Preserved remains and objects connected with royal burial'),
        ('Best for', 'Learning about mummification and ancient beliefs about the afterlife'),
      ];
    }
    if (title == 'Egyptian Heritage') {
      return const [
        ('Location', 'Cairo and the historic sites of the Nile Valley'),
        ('Highlights', 'Monuments, artifacts, and traditions spanning many eras'),
        ('Best for', 'A broad introduction to Egypt’s history and culture'),
      ];
    }
    return const [
      ('About', 'Explore this recommended destination and its highlights.'),
      ('Tip', 'Ask the chatbot for more details before planning your visit.'),
    ];
  }
}

class _FactCard extends StatelessWidget {
  const _FactCard({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: colors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            detail,
            style: TextStyle(color: colors.textPrimary, height: 1.4),
          ),
        ],
      ),
    );
  }
}
