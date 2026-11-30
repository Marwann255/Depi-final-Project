import 'package:cloud_firestore/cloud_firestore.dart';

class TripPlaceModel {
  const TripPlaceModel({
    required this.id,
    required this.name,
    required this.visited,
    required this.createdAt,
  });

  final String id;
  final String name;
  final bool visited;
  final DateTime createdAt;

  TripPlaceModel copyWith({
    String? id,
    String? name,
    bool? visited,
    DateTime? createdAt,
  }) {
    return TripPlaceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      visited: visited ?? this.visited,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory TripPlaceModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final createdAtField = data['createdAt'];

    return TripPlaceModel(
      id: doc.id,
      name: (data['name'] as String? ?? '').trim(),
      visited: data['visited'] as bool? ?? false,
      createdAt: createdAtField is Timestamp
          ? createdAtField.toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'visited': visited,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TripPlaceModel &&
        other.id == id &&
        other.name == name &&
        other.visited == visited &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(id, name, visited, createdAt);
}
