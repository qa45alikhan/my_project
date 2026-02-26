import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/comment_model.dart';
import 'firebase_comment_service.dart';

class LocalCommentService {
  static const String _commentsKey = 'local_comments';

  Future<List<CommentModel>> getComments(String postId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final prefs = await SharedPreferences.getInstance();
    final commentsJson = prefs.getString(_commentsKey);

    if (commentsJson != null && commentsJson.isNotEmpty) {
      try {
        final Map<String, dynamic> allComments = jsonDecode(commentsJson);
        final List<dynamic> postComments = allComments[postId] ?? [];
        return postComments.map((data) => CommentModel.fromJson(data)).toList();
      } catch (e) {
        print('Error parsing comments: $e');
      }
    }

    return [];
  }

  Future<void> addComment(CommentModel comment) async {
    final prefs = await SharedPreferences.getInstance();
    final commentsJson = prefs.getString(_commentsKey);
    Map<String, dynamic> allComments = {};

    if (commentsJson != null && commentsJson.isNotEmpty) {
      try {
        allComments = jsonDecode(commentsJson);
      } catch (e) {
        print('Error parsing comments: $e');
      }
    }

    final postComments = allComments[comment.postId] ?? [];
    postComments.insert(0, comment.toJson()); // Add to beginning

    allComments[comment.postId] = postComments;
    await prefs.setString(_commentsKey, jsonEncode(allComments));
  }

  Future<void> addReply(String commentId, CommentModel reply) async {
    final prefs = await SharedPreferences.getInstance();
    final commentsJson = prefs.getString(_commentsKey);

    if (commentsJson != null && commentsJson.isNotEmpty) {
      try {
        final Map<String, dynamic> allComments = jsonDecode(commentsJson);

        // Find the comment across all posts
        for (final postId in allComments.keys) {
          final List<dynamic> postComments = allComments[postId];
          final commentIndex = postComments.indexWhere((c) => c['id'] == commentId);

          if (commentIndex != -1) {
            final comment = postComments[commentIndex];
            final replies = List<dynamic>.from(comment['replies'] ?? []);
            replies.insert(0, reply.toJson()); // Add to beginning
            comment['replies'] = replies;
            allComments[postId] = postComments;

            await prefs.setString(_commentsKey, jsonEncode(allComments));
            break;
          }
        }
      } catch (e) {
        print('Error adding reply: $e');
      }
    }
  }

  Future<void> toggleCommentLike(String commentId, String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final commentsJson = prefs.getString(_commentsKey);

    if (commentsJson != null && commentsJson.isNotEmpty) {
      try {
        final Map<String, dynamic> allComments = jsonDecode(commentsJson);

        // Find the comment across all posts
        for (final postId in allComments.keys) {
          final List<dynamic> postComments = allComments[postId];
          final commentIndex = postComments.indexWhere((c) => c['id'] == commentId);

          if (commentIndex != -1) {
            final comment = postComments[commentIndex];
            final likes = List<String>.from(comment['likes'] ?? []);

            if (likes.contains(userId)) {
              likes.remove(userId);
            } else {
              likes.add(userId);
            }

            comment['likes'] = likes;
            allComments[postId] = postComments;

            await prefs.setString(_commentsKey, jsonEncode(allComments));

            // Also toggle like in Firebase
            try {
              await FirebaseCommentService().toggleCommentLike(commentId, userId);
            } catch (e) {
              print('Error toggling comment like in Firebase: $e');
            }

            break;
          }
        }
      } catch (e) {
        print('Error toggling comment like: $e');
      }
    }
  }

  Future<void> toggleReplyLike(String commentId, String replyId, String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final commentsJson = prefs.getString(_commentsKey);

    if (commentsJson != null && commentsJson.isNotEmpty) {
      try {
        final Map<String, dynamic> allComments = jsonDecode(commentsJson);

        // Find the comment across all posts
        for (final postId in allComments.keys) {
          final List<dynamic> postComments = allComments[postId];
          final commentIndex = postComments.indexWhere((c) => c['id'] == commentId);

          if (commentIndex != -1) {
            final comment = postComments[commentIndex];
            final replies = List<dynamic>.from(comment['replies'] ?? []);
            final replyIndex = replies.indexWhere((r) => r['id'] == replyId);

            if (replyIndex != -1) {
              final reply = replies[replyIndex];
              final likes = List<String>.from(reply['likes'] ?? []);

              if (likes.contains(userId)) {
                likes.remove(userId);
              } else {
                likes.add(userId);
              }

              reply['likes'] = likes;
              comment['replies'] = replies;
              allComments[postId] = postComments;

              await prefs.setString(_commentsKey, jsonEncode(allComments));

              // Also toggle like in Firebase
              try {
                await FirebaseCommentService().toggleReplyLike(commentId, replyId, userId);
              } catch (e) {
                print('Error toggling reply like in Firebase: $e');
              }

              break;
            }
          }
        }
      } catch (e) {
        print('Error toggling reply like: $e');
      }
    }
  }

  Stream<List<CommentModel>> getCommentsStream(String postId) {
    // For local storage, we'll simulate a stream by returning a stream that emits the current comments
    return Stream.fromFuture(getComments(postId));
  }

  Stream<List<CommentModel>> getRepliesStream(String commentId) {
    // For local storage, we'll return an empty stream since replies are handled differently
    return Stream.value([]);
  }
}
