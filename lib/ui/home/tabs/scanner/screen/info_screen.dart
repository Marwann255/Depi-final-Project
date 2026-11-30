import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pharoh_lense/core/router/route_name.dart';
import 'package:pharoh_lense/core/service/artifact_repository.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  static const _gold = Color(0xffd4af37);
  static const _bg = Color(0xff1e1b18);

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final data = args is Map ? args : const {};
    final id = data['id'] is int ? data['id'] as int : int.tryParse('${data['id']}');
    final artifact = id == null ? null : ArtifactRepository.byId(id);
    if (artifact == null) {
      return Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(title: const Text('Artifact info')),
        body: const Center(
          child: Text('Artifact information is unavailable.', style: TextStyle(color: Colors.white)),
        ),
      );
    }

    final title = artifact['title']?.toString() ?? 'Ancient Artifact';
    final period = artifact['period']?.toString() ?? 'Ancient Egypt';
    final category = artifact['category']?.toString() ?? 'Artifact';
    final start = artifact['start_bce'];
    final end = artifact['end_bce'];
    final dates = start != null && end != null
        ? '${(start as num).abs().toInt()} – ${(end as num).abs().toInt()} BCE'
        : period;
    final photoPath = data['photoPath']?.toString();
    final score = data['score'] is num ? (data['score'] as num).toDouble() : null;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: _gold,
        title: const Text('Artifact information'),
        actions: [
          IconButton(
            tooltip: 'Home',
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context, RouteName.home, (_) => false,
            ),
            icon: const Icon(Icons.home_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: photoPath == null
                ? Container(color: const Color(0xfffff8f5), width: double.infinity)
                : Image.file(File(photoPath), width: double.infinity, fit: BoxFit.cover),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
            decoration: const BoxDecoration(
              color: Color(0xff201d1a),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600))),
                  const SizedBox(height: 18),
                  Text(
                    artifact['description']?.toString() ??
                        '$title is part of the ancient Egyptian collection. Explore its period, category, and cultural context with your tour guide.',
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.35),
                  ),
                  if (score != null) ...[
                    const SizedBox(height: 5),
                    Text('Match confidence ${(score * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _InfoChip(label: 'Period', value: period),
                      const SizedBox(width: 8),
                      _InfoChip(label: 'Category', value: category),
                      const SizedBox(width: 8),
                      _InfoChip(label: 'Date', value: dates),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, RouteName.chatbot),
                      icon: const Icon(Icons.smart_toy_outlined),
                      label: const Text('Ask Your Tour Guide'),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xffd8d8d8), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(context, RouteName.home, (_) => false),
                      child: const Text('Continue to Home', style: TextStyle(color: _gold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  const _InfoChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(color: const Color(0xff2a2723), borderRadius: BorderRadius.circular(10)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xffd4af37), fontSize: 10)),
        const SizedBox(height: 3),
        Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11)),
      ]),
    ),
  );
}
