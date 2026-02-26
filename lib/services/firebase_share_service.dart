import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';
import '../models/post_model.dart';

class ShareModel {
  final String id;
  final String postId;
  final String userId;
  final String username;
  final String shareType; // 'native', 'link', 'text'
  final String? shareText;
  final DateTime timestamp;

  ShareModel({
    required this.id,
    required this.postId,
    required this.userId,
    required this.username,
    required this.shareType,
    this.shareText,
    required this.timestamp,
  });

  factory ShareModel.fromMap(Map<String, dynamic> map, String id) {
    return ShareModel(
      id: id,
      postId: map['postId'] ?? '',
      userId: map['userId'] ?? '',
      username: map['username'] ?? '',
      shareType: map['shareType'] ?? 'native',
      shareText: map['shareText'],
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'userId': userId,
      'username': username,
      'shareType': shareType,
      'shareText': shareText,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}

class FirebaseShareService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Share a post and store the share event
  Future<void> sharePost({
    required String postId,
    required String userId,
    required String username,
    required String shareType,
    String? shareText,
  }) async {
    try {
      print('FirebaseShareService: Sharing post $postId by $username');

      // Store share event in Firestore
      final share = ShareModel(
        id: '', // Will be set by Firestore
        postId: postId,
        userId: userId,
        username: username,
        shareType: shareType,
        shareText: shareText,
        timestamp: DateTime.now(),
      );

      await _firestore.collection('shares').add(share.toMap());

      // Update post's share count
      await _incrementPostShareCount(postId);

      print('FirebaseShareService: Share event stored successfully');
    } catch (e) {
      print('FirebaseShareService: Error storing share event: $e');
      throw e;
    }
  }

  // Share post with native share functionality
  Future<void> sharePostNative(PostModel post, String userId, String username) async {
    try {
      final String shareText = 'Check out this ${post.skillTag} post by @${post.username}!\n\n"${post.description}"\n\nShared from SkillNet';

      // Use native share functionality
      await Share.share(shareText, subject: 'SkillNet Post');

      // Store the share event
      await sharePost(
        postId: post.id,
        userId: userId,
        username: username,
        shareType: 'native',
        shareText: shareText,
      );
    } catch (e) {
      print('FirebaseShareService: Error sharing post natively: $e');
      throw e;
    }
  }

  // Share post as link (for future implementation)
  Future<void> sharePostAsLink(PostModel post, String userId, String username) async {
    try {
      // Generate a shareable link (placeholder for future implementation)
      final String shareLink = 'https://skillnet.app/post/${post.id}';
      final String shareText = 'Check out this post: $shareLink';

      await Share.share(shareText, subject: 'SkillNet Post');

      // Store the share event
      await sharePost(
        postId: post.id,
        userId: userId,
        username: username,
        shareType: 'link',
        shareText: shareText,
      );
    } catch (e) {
      print('FirebaseShareService: Error sharing post as link: $e');
      throw e;
    }
  }

  // Share post as text only
  Future<void> sharePostAsText(PostModel post, String userId, String username) async {
    try {
      final String shareText = '"${post.description}" - @${post.username} on SkillNet';

      await Share.share(shareText, subject: 'SkillNet Post');

      // Store the share event
      await sharePost(
        postId: post.id,
        userId: userId,
        username: username,
        shareType: 'text',
        shareText: shareText,
      );
    } catch (e) {
      print('FirebaseShareService: Error sharing post as text: $e');
      throw e;
    }
  }

  // Increment post share count
  Future<void> _incrementPostShareCount(String postId) async {
    try {
      final postRef = _firestore.collection('posts').doc(postId);
      await postRef.update({
        'shareCount': FieldValue.increment(1),
      });
    } catch (e) {
      print('FirebaseShareService: Error incrementing share count: $e');
      // Don't throw here as it's not critical
    }
  }

  // Get share count for a post
  Future<int> getShareCount(String postId) async {
    try {
      final sharesQuery = await _firestore
          .collection('shares')
          .where('postId', isEqualTo: postId)
          .get();

      return sharesQuery.docs.length;
    } catch (e) {
      print('FirebaseShareService: Error getting share count: $e');
      return 0;
    }
  }

  // Get shares for a post
  Stream<List<ShareModel>> getSharesForPost(String postId) {
    return _firestore
        .collection('shares')
        .where('postId', isEqualTo: postId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => ShareModel.fromMap(doc.data(), doc.id)).toList();
        });
  }

  // Get shares by a user
  Stream<List<ShareModel>> getSharesByUser(String userId) {
    return _firestore
        .collection('shares')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => ShareModel.fromMap(doc.data(), doc.id)).toList();
        });
  }

  // Get total shares count for a user
  Future<int> getTotalSharesByUser(String userId) async {
    try {
      final sharesQuery = await _firestore
          .collection('shares')
          .where('userId', isEqualTo: userId)
          .get();

      return sharesQuery.docs.length;
    } catch (e) {
      print('FirebaseShareService: Error getting total shares by user: $e');
      return 0;
    }
  }
}
