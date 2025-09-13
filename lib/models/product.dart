import 'package:objectbox/objectbox.dart';

@Entity()
class Product {
  @Id()
  int id = 0;

  int apiId; // Original API ID
  int userId;
  String title;
  String body;
  String? sellerName;
  String? imageUrl;
  DateTime createdAt;
  DateTime updatedAt;

  Product({
    required this.apiId,
    required this.userId,
    required this.title,
    required this.body,
    this.sellerName,
    this.imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Convert from JSON (API response)
  factory Product.fromJson(Map<String, dynamic> json) {
    final product = Product(
      apiId: json['id'] ?? 0,
      userId: json['userId'] ?? 0,
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return product;
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'sellerName': sellerName,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Generate random image URL using picsum.photos
  String get placeholderImageUrl {
    return imageUrl ?? 'https://picsum.photos/300/200?random=$id';
  }

  // Get truncated description for list view
  String get shortDescription {
    if (body.length <= 100) return body;
    return '${body.substring(0, 100)}...';
  }
}
