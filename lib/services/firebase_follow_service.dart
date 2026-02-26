import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'firebase_notification_service.dart';

class FirebaseFollowService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Follow a user
  Future<void> followUser(String currentUserId, String targetUserId) async {
    try {
      print('FirebaseFollowService: Following user $targetUserId by $currentUserId');

      // Get current user data
      final currentUserDoc = await _firestore.collection('users').doc(currentUserId).get();
      if (!currentUserDoc.exists) throw Exception('Current user not found');

      final currentUserData = currentUserDoc.data()!;
      final currentFollowing = List<String>.from(currentUserData['following'] ?? []);

      // Get target user data
      final targetUserDoc = await _firestore.collection('users').doc(targetUserId).get();
      if (!targetUserDoc.exists) throw Exception('Target user not found');

      final targetUserData = targetUserDoc.data()!;
      final targetFollowers = List<String>.from(targetUserData['followers'] ?? []);

      // Check if already following
      if (currentFollowing.contains(targetUserId)) {
        print('FirebaseFollowService: Already following');
        return;
      }

      // Update following list
      currentFollowing.add(targetUserId);
      await _firestore.collection('users').doc(currentUserId).update({
        'following': currentFollowing,
      });

      // Update followers list
      targetFollowers.add(currentUserId);
      await _firestore.collection('users').doc(targetUserId).update({
        'followers': targetFollowers,
      });

      // Create follow notification
      final notificationService = FirebaseNotificationService();
      await notificationService.createNotification(
        userId: targetUserId,
        type: 'follow',
        message: '${currentUserData['username'] ?? 'Someone'} started following you',
        senderId: currentUserId,
        senderUsername: currentUserData['username'] ?? 'Unknown User',
      );

      print('FirebaseFollowService: Follow operation completed successfully');
    } catch (e) {
      print('FirebaseFollowService: Error following user: $e');
      throw e;
    }
  }

  // Unfollow a user
  Future<void> unfollowUser(String currentUserId, String targetUserId) async {
    try {
      print('FirebaseFollowService: Unfollowing user $targetUserId by $currentUserId');

      // Get current user data
      final currentUserDoc = await _firestore.collection('users').doc(currentUserId).get();
      if (!currentUserDoc.exists) throw Exception('Current user not found');

      final currentUserData = currentUserDoc.data()!;
      final currentFollowing = List<String>.from(currentUserData['following'] ?? []);

      // Get target user data
      final targetUserDoc = await _firestore.collection('users').doc(targetUserId).get();
      if (!targetUserDoc.exists) throw Exception('Target user not found');

      final targetUserData = targetUserDoc.data()!;
      final targetFollowers = List<String>.from(targetUserData['followers'] ?? []);

      // Check if not following
      if (!currentFollowing.contains(targetUserId)) {
        print('FirebaseFollowService: Not following');
        return;
      }

      // Update following list
      currentFollowing.remove(targetUserId);
      await _firestore.collection('users').doc(currentUserId).update({
        'following': currentFollowing,
      });

      // Update followers list
      targetFollowers.remove(currentUserId);
      await _firestore.collection('users').doc(targetUserId).update({
        'followers': targetFollowers,
      });

      print('FirebaseFollowService: Unfollow operation completed successfully');
    } catch (e) {
      print('FirebaseFollowService: Error unfollowing user: $e');
      throw e;
    }
  }

  // Check if user is following another user
  Future<bool> isFollowing(String currentUserId, String targetUserId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(currentUserId).get();
      if (!userDoc.exists) return false;

      final following = List<String>.from(userDoc.data()!['following'] ?? []);
      return following.contains(targetUserId);
    } catch (e) {
      print('FirebaseFollowService: Error checking follow status: $e');
      return false;
    }
  }

  // Get following list for a user
  Future<List<String>> getFollowing(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return [];

      return List<String>.from(userDoc.data()!['following'] ?? []);
    } catch (e) {
      print('FirebaseFollowService: Error getting following list: $e');
      return [];
    }
  }

  // Get followers list for a user
  Future<List<String>> getFollowers(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return [];

      return List<String>.from(userDoc.data()!['followers'] ?? []);
    } catch (e) {
      print('FirebaseFollowService: Error getting followers list: $e');
      return [];
    }
  }

  // Get follow stats for a user
  Future<Map<String, int>> getFollowStats(String userId) async {
    try {
      final following = await getFollowing(userId);
      final followers = await getFollowers(userId);

      return {
        'following': following.length,
        'followers': followers.length,
      };
    } catch (e) {
      print('FirebaseFollowService: Error getting follow stats: $e');
      return {'following': 0, 'followers': 0};
    }
  }
}
