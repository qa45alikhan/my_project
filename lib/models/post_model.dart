//post_model.dart
import 'reaction_model.dart';

class PostModel {
  final String id;
  final String userId;
  final String username;
  final String? videoUrl;
  final String? imageUrl;
  final String description;
  final String skillTag;
  final List<String> likes;
  final List<ReactionModel> reactions;
  final List<String> comments;
  final DateTime timestamp;

  PostModel({
    required this.id,
    required this.userId,
    required this.username,
    this.videoUrl,
    this.imageUrl,
    required this.description,
    required this.skillTag,
    required this.likes,
    required this.reactions,
    required this.comments,
    required this.timestamp,
  });

  // Convert to JSON for local storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'username': username,
      'videoUrl': videoUrl,
      'imageUrl': imageUrl,
      'description': description,
      'skillTag': skillTag,
      'likes': likes,
      'reactions': reactions.map((r) => r.toJson()).toList(),
      'comments': comments,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  // Create from JSON for local storage
  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      username: json['username'] ?? '',
      videoUrl: json['videoUrl'],
      imageUrl: json['imageUrl'],
      description: json['description'] ?? '',
      skillTag: json['skillTag'] ?? '',
      likes: List<String>.from(json['likes'] ?? []),
      reactions: (json['reactions'] as List<dynamic>?)
          ?.map((r) => ReactionModel.fromJson(r))
          .toList() ?? [],
      comments: List<String>.from(json['comments'] ?? []),

      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
    );
  }
}
