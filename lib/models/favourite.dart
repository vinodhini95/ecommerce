import 'package:objectbox/objectbox.dart';

@Entity()
class Favourite {
  @Id()
  int id = 0;

  @Unique()
  int productApiId; // Links to Product's apiId
  DateTime createdAt;

  Favourite({
    required this.productApiId,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productApiId': productApiId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create from JSON
  factory Favourite.fromJson(Map<String, dynamic> json) {
    return Favourite(
      productApiId: json['productApiId'] ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
