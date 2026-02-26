class NotificationModel {
  final String id;
  final String type; // 'like', 'comment', 'follow', 'skill_match', 'message'
  final String title;
  final String message;
  final String senderId;
  final String senderUsername;
  final String? senderAvatarUrl;
  final String? postId;
  final String? skillTag;
  final DateTime timestamp;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.senderId,
    required this.senderUsername,
    this.senderAvatarUrl,
    this.postId,
    this.skillTag,
    required this.timestamp,
    this.isRead = false,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      senderId: json['senderId'] ?? '',
      senderUsername: json['senderUsername'] ?? '',
      senderAvatarUrl: json['senderAvatarUrl'],
      postId: json['postId'],
      skillTag: json['skillTag'],
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      isRead: json['isRead'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'message': message,
      'senderId': senderId,
      'senderUsername': senderUsername,
      'senderAvatarUrl': senderAvatarUrl,
      'postId': postId,
      'skillTag': skillTag,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
    };
  }

  NotificationModel copyWith({
    String? id,
    String? type,
    String? title,
    String? message,
    String? senderId,
    String? senderUsername,
    String? senderAvatarUrl,
    String? postId,
    String? skillTag,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      senderId: senderId ?? this.senderId,
      senderUsername: senderUsername ?? this.senderUsername,
      senderAvatarUrl: senderAvatarUrl ?? this.senderAvatarUrl,
      postId: postId ?? this.postId,
      skillTag: skillTag ?? this.skillTag,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}
