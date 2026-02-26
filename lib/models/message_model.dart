//message_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'reaction_model.dart';

class MessageModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;
  final bool isRead;
  final List<String> likes;
  final List<ReactionModel> reactions;
  final List<MessageModel> replies;
  final String? imageUrl;
  final String? videoUrl;
  final String? fileUrl;
  final String? fileName;
  final String? replyToMessageId;
  final String? replyToContent;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    this.isRead = false,
    this.likes = const [],
    this.reactions = const [],
    this.replies = const [],
    this.imageUrl,
    this.videoUrl,
    this.fileUrl,
    this.fileName,
    this.replyToMessageId,
    this.replyToContent,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    // Handle Firestore Timestamp
    DateTime parseTimestamp(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is Timestamp) return value.toDate();
      if (value is String) {
        try {
          return DateTime.parse(value);
        } catch (e) {
          return DateTime.now();
        }
      }
      return DateTime.now();
    }

    return MessageModel(
      id: json['id'] ?? '',
      senderId: json['senderId'] ?? '',
      receiverId: json['receiverId'] ?? '',
      content: json['content'] ?? '',
      timestamp: parseTimestamp(json['timestamp']),
      isRead: json['isRead'] ?? false,
      likes: List<String>.from(json['likes'] ?? []),
      reactions: (json['reactions'] as List<dynamic>?)
          ?.map((r) => ReactionModel.fromJson(r))
          .toList() ?? [],
      replies: (json['replies'] as List<dynamic>?)
          ?.map((r) => MessageModel.fromJson(r))
          .toList() ?? [],
      imageUrl: json['imageUrl'],
      videoUrl: json['videoUrl'],
      fileUrl: json['fileUrl'],
      fileName: json['fileName'],
      replyToMessageId: json['replyToMessageId'],
      replyToContent: json['replyToContent'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'likes': likes,
      'reactions': reactions.map((r) => r.toJson()).toList(),
      'replies': replies.map((r) => r.toJson()).toList(),
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'replyToMessageId': replyToMessageId,
      'replyToContent': replyToContent,
    };
  }

  MessageModel copyWith({
    bool? isRead,
    List<String>? likes,
    List<ReactionModel>? reactions,
    List<MessageModel>? replies,
    String? imageUrl,
    String? videoUrl,
    String? fileUrl,
    String? fileName,
    String? replyToMessageId,
    String? replyToContent,
  }) {
    return MessageModel(
      id: this.id,
      senderId: this.senderId,
      receiverId: this.receiverId,
      content: this.content,
      timestamp: this.timestamp,
      isRead: isRead ?? this.isRead,
      likes: likes ?? this.likes,
      reactions: reactions ?? this.reactions,
      replies: replies ?? this.replies,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      fileUrl: fileUrl ?? this.fileUrl,
      fileName: fileName ?? this.fileName,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      replyToContent: replyToContent ?? this.replyToContent,
    );
  }
}
