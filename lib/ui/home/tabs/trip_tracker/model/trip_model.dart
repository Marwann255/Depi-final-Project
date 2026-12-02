import 'package:cloud_firestore/cloud_firestore.dart';

class TripModel {
  const TripModel({
    required this.id,
    required this.name,
    required this.createdAt,
    this.totalPlaces = 0,
    this.visitedPlaces = 0,
  });

  final String id;
  final String name;
  final DateTime createdAt;
  final int totalPlaces;
  final int visitedPlaces;

  double get progress {
    if (totalPlaces <= 0) return 0;
    return (visitedPlaces / totalPlaces).clamp(0.0, 1.0);
  }

  int get progressPercent => (progress * 100).round();

  TripModel copyWith({
    String? id,
    String? name,
    DateTime? createdAt,
    int? totalPlaces,
    int? visitedPlaces,
  }) {
    return TripModel(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      totalPlaces: totalPlaces ?? this.totalPlaces,
      visitedPlaces: visitedPlaces ?? this.visitedPlaces,
    );
  }

  factory TripModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawTotal = (data['totalPlaces'] as num?)?.toInt() ?? 0;
    final total = rawTotal < 0 ? 0 : rawTotal;
    final rawVisited = (data['visitedPlaces'] as num?)?.toInt() ?? 0;
    final visited = rawVisited.clamp(0, total);
    final createdAtField = data['createdAt'];

    return TripModel(
      id: doc.id,
      name: (data['name'] as String? ?? '').trim(),
      createdAt: createdAtField is Timestamp
          ? createdAtField.toDate()
          : DateTime.now(),
      totalPlaces: total,
      visitedPlaces: visited,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'createdAt': Timestamp.fromDate(createdAt),
      'totalPlaces': totalPlaces,
      'visitedPlaces': visitedPlaces,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TripModel &&
        other.id == id &&
        other.name == name &&
        other.createdAt == createdAt &&
        other.totalPlaces == totalPlaces &&
        other.visitedPlaces == visitedPlaces;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, createdAt, totalPlaces, visitedPlaces);
}
