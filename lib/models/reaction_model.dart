class ReactionModel {
  final String userId;
  final String emoji;
  final DateTime timestamp;

  ReactionModel({
    required this.userId,
    required this.emoji,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'emoji': emoji,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ReactionModel.fromJson(Map<String, dynamic> json) {
    return ReactionModel(
      userId: json['userId'],
      emoji: json['emoji'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}
