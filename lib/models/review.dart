import 'package:objectbox/objectbox.dart';

@Entity()
class Review {
  @Id()
  int id = 0;

  int apiId; // Original API comment ID
  int postId; // Links to product's apiId
  String name;
  String email;
  String body;
  bool isLocal; // True if added locally, false if from API
  DateTime createdAt;
  DateTime updatedAt;

  Review({
    required this.apiId,
    required this.postId,
    required this.name,
    required this.email,
    required this.body,
    this.isLocal = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Convert from JSON (API response)
  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      apiId: json['id'] ?? 0,
      postId: json['postId'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      body: json['body'] ?? '',
      isLocal: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // Create local review
  factory Review.createLocal({
    required int postId,
    required String name,
    required String email,
    required String body,
  }) {
    return Review(
      apiId: DateTime.now().millisecondsSinceEpoch, // Use timestamp as unique ID
      postId: postId,
      name: name,
      email: email,
      body: body,
      isLocal: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'apiId': apiId,
      'postId': postId,
      'name': name,
      'email': email,
      'body': body,
      'isLocal': isLocal,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Get formatted date
  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }
}
