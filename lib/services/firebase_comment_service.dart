import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/comment_model.dart';

class FirebaseCommentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add a comment to Firestore
  Future<void> addComment(CommentModel comment) async {
    try {
      print('FirebaseCommentService: Adding comment for postId: ${comment.postId}');
      print('FirebaseCommentService: Comment content: ${comment.content}');
      print('FirebaseCommentService: User: ${comment.username} (${comment.userId})');

      // Create data map without 'id' and 'replies' fields since Firestore generates ID and replies are subcollections
      final commentData = {
        'postId': comment.postId,
        'userId': comment.userId,
        'username': comment.username,
        'content': comment.content,
        'timestamp': Timestamp.fromDate(comment.timestamp),
        'likes': comment.likes,
      };

      print('FirebaseCommentService: Comment data: $commentData');
      final docRef = await _firestore.collection('comments').add(commentData);
      print('FirebaseCommentService: Comment added successfully with ID: ${docRef.id}');
    } catch (e) {
      print('FirebaseCommentService: Error adding comment: $e');
      print('FirebaseCommentService: Error type: ${e.runtimeType}');
      print('FirebaseCommentService: Stack trace: ${e.toString()}');
      throw e;
    }
  }

  // Add a reply to a comment
  Future<void> addReply(String commentId, CommentModel reply) async {
    try {
      // Create data map without 'id' and 'replies' fields since Firestore generates ID and replies are subcollections
      final replyData = {
        'postId': reply.postId,
        'userId': reply.userId,
        'username': reply.username,
        'content': reply.content,
        'timestamp': Timestamp.fromDate(reply.timestamp),
        'likes': reply.likes,
      };
      // Add reply as a subcollection of the comment
      await _firestore
          .collection('comments')
          .doc(commentId)
          .collection('replies')
          .add(replyData);
    } catch (e) {
      print('Error adding reply: $e');
      throw e;
    }
  }

  // Get comments for a post
  Stream<List<CommentModel>> getComments(String postId) {
    print('FirebaseCommentService: Setting up comments stream for postId: $postId');
    return _firestore
        .collection('comments')
        .where('postId', isEqualTo: postId)
        .snapshots()
        .map((snapshot) {
          print('FirebaseCommentService: Received ${snapshot.docs.length} comment documents');
          return snapshot.docs.map((doc) {
            try {
              final data = doc.data();
              data['id'] = doc.id;
              print('FirebaseCommentService: Processing comment ${doc.id}: ${data['content']} by ${data['username']}');
              final comment = CommentModel.fromJson(data);
              print('FirebaseCommentService: Successfully parsed comment: ${comment.content}');
              return comment;
            } catch (e) {
              print('FirebaseCommentService: Error parsing comment ${doc.id}: $e');
              print('FirebaseCommentService: Raw data: ${doc.data()}');
              rethrow;
            }
          }).toList();
        });
  }

  // Get replies for a comment
  Stream<List<CommentModel>> getReplies(String commentId) {
    return _firestore
        .collection('comments')
        .doc(commentId)
        .collection('replies')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return CommentModel.fromJson(data);
          }).toList();
        });
  }

  // Toggle like on a comment
  Future<void> toggleCommentLike(String commentId, String userId) async {
    try {
      final commentRef = _firestore.collection('comments').doc(commentId);
      final commentDoc = await commentRef.get();

      if (commentDoc.exists) {
        final data = commentDoc.data()!;
        final likes = List<String>.from(data['likes'] ?? []);

        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }

        await commentRef.update({'likes': likes});
      }
    } catch (e) {
      print('Error toggling comment like: $e');
      throw e;
    }
  }

  // Toggle like on a reply
  Future<void> toggleReplyLike(String commentId, String replyId, String userId) async {
    try {
      final replyRef = _firestore
          .collection('comments')
          .doc(commentId)
          .collection('replies')
          .doc(replyId);

      final replyDoc = await replyRef.get();

      if (replyDoc.exists) {
        final data = replyDoc.data()!;
        final likes = List<String>.from(data['likes'] ?? []);

        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }

        await replyRef.update({'likes': likes});
      } else {
        print('Reply $replyId not found in Firebase');
        throw Exception('Reply not found in Firebase');
      }
    } catch (e) {
      print('Error toggling reply like: $e');
      throw e;
    }
  }

  // Delete a comment
  Future<void> deleteComment(String commentId) async {
    try {
      await _firestore.collection('comments').doc(commentId).delete();
    } catch (e) {
      print('Error deleting comment: $e');
      throw e;
    }
  }

  // Delete a reply
  Future<void> deleteReply(String commentId, String replyId) async {
    try {
      await _firestore
          .collection('comments')
          .doc(commentId)
          .collection('replies')
          .doc(replyId)
          .delete();
    } catch (e) {
      print('Error deleting reply: $e');
      throw e;
    }
  }
}
