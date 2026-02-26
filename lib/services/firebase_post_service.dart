import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';

class FirebasePostService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add a post to Firestore
  Future<void> addPost(PostModel post) async {
    try {
      final postData = {
        'id': post.id,
        'userId': post.userId,
        'username': post.username,
        'videoUrl': post.videoUrl,
        'imageUrl': post.imageUrl,
        'description': post.description,
        'skillTag': post.skillTag,
        'likes': post.likes,
        'reactions': post.reactions.map((r) => r.toJson()).toList(),
        'comments': post.comments,
        'timestamp': Timestamp.fromDate(post.timestamp),
        'shares': 0, // Initialize shares count
      };

      await _firestore.collection('posts').doc(post.id).set(postData);
    } catch (e) {
      print('Error adding post to Firebase: $e');
      throw e;
    }
  }

  // Toggle like on a post
  Future<void> togglePostLike(String postId, String userId, {PostModel? postData}) async {
    try {
      final postRef = _firestore.collection('posts').doc(postId);
      final postDoc = await postRef.get();

      if (postDoc.exists) {
        final data = postDoc.data()!;
        final likes = List<String>.from(data['likes'] ?? []);

        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }

        await postRef.update({'likes': likes});
      } else if (postData != null) {
        // If post doesn't exist in Firebase, add it first
        print('Post $postId not found in Firebase, adding it first');
        await addPost(postData);

        // Now toggle the like
        final likes = List<String>.from(postData.likes);
        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }
        await postRef.update({'likes': likes});
      } else {
        throw Exception('Post not found in Firebase and no post data provided');
      }
    } catch (e) {
      print('Error toggling post like: $e');
      throw e;
    }
  }

  // Get posts from Firestore
  Stream<List<PostModel>> getPosts() {
    return _firestore
        .collection('posts')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return PostModel.fromJson(data);
          }).toList();
        });
  }

  // Get a single post
  Future<PostModel?> getPost(String postId) async {
    try {
      final doc = await _firestore.collection('posts').doc(postId).get();
      if (doc.exists) {
        return PostModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Error getting post: $e');
      return null;
    }
  }

  // Initialize default posts in Firebase if they don't exist
  Future<void> initializeDefaultPosts(List<PostModel> defaultPosts) async {
    try {
      for (final post in defaultPosts) {
        final doc = await _firestore.collection('posts').doc(post.id).get();
        if (!doc.exists) {
          await addPost(post);
        }
      }
    } catch (e) {
      print('Error initializing default posts: $e');
    }
  }
}
