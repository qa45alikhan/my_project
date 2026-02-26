//mock_data_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../models/message_model.dart';
import '../models/chat_model.dart';
import '../models/comment_model.dart';
import 'chat_preferences_service.dart';
import 'firebase_post_service.dart';
import 'firebase_comment_service.dart';

class MockDataService {
  static const String _postsKey = 'mock_posts';
  static const String _usersKey = 'mock_users';
  static const String _commentsKey = 'mock_comments';

  Future<List<PostModel>> getPosts() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    final prefs = await SharedPreferences.getInstance();
    final postsJson = prefs.getString(_postsKey);

    if (postsJson != null && postsJson.isNotEmpty) {
      try {
        final List<dynamic> postsData = jsonDecode(postsJson);
        return postsData.map((data) => PostModel.fromJson(data)).toList();
      } catch (e) {
        print('Error parsing posts: $e');
      }
    }

    // Return default posts if none stored
    return _getDefaultPosts();
  }

  List<PostModel> _getDefaultPosts() {
    return [
      PostModel(
        id: '1',
        userId: 'user1',
        username: 'Michael Chen',
        description: 'Flutter: Weather App UI walkthrough! Check out the code below.',
        imageUrl: 'https://picsum.photos/400/200?random=1',
        skillTag: 'Flutter',
        likes: ['user2', 'user3'],
        reactions: [],
        comments: [],
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      PostModel(
        id: '2',
        userId: 'user2',
        username: 'Sarah Johnson',
        description: 'Python data visualization with matplotlib. Here\'s how to create stunning charts!',
        imageUrl: 'https://picsum.photos/400/200?random=2',
        skillTag: 'Python',
        likes: ['user1'],
        reactions: [],
        comments: [],
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      ),
      PostModel(
        id: '3',
        userId: 'user3',
        username: 'Alex Rodriguez',
        description: 'UI/UX Design principles for mobile apps. Focus on user experience!',
        imageUrl: null,
        skillTag: 'Design',
        likes: ['user1', 'user2', 'user4'],
        reactions: [],
        comments: [],
        timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      ),
      PostModel(
        id: '4',
        userId: 'user4',
        username: 'Emma Davis',
        description: 'Machine learning basics with scikit-learn. Starting with linear regression.',
        imageUrl: 'https://picsum.photos/400/200?random=3',
        skillTag: 'Data Science',
        likes: ['user1', 'user3'],
        reactions: [],
        comments: [],
        timestamp: DateTime.now().subtract(const Duration(hours: 8)),
      ),
      PostModel(
        id: '5',
        userId: 'user1',
        username: 'Michael Chen',
        description: 'Flutter animation tutorial! Learn how to create smooth transitions.',
        videoUrl: 'https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_1mb.mp4',
        skillTag: 'Flutter',
        likes: ['user2', 'user4'],
        reactions: [],
        comments: [],
        timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      PostModel(
        id: '6',
        userId: 'user2',
        username: 'Sarah Johnson',
        description: 'Python web scraping tutorial using BeautifulSoup!',
        videoUrl: 'https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_2mb.mp4',
        skillTag: 'Python',
        likes: ['user1', 'user3'],
        reactions: [],
        comments: [],
        timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      ),
    ];
  }

  Future<List<UserModel>> getUsers() async {
    await Future.delayed(const Duration(milliseconds: 500));

    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);

    if (usersJson != null && usersJson.isNotEmpty) {
      try {
        final List<dynamic> usersData = jsonDecode(usersJson);
        return usersData.map((data) => UserModel.fromJson(data)).toList();
      } catch (e) {
        print('Error parsing users: $e');
      }
    }

    return _getDefaultUsers();
  }

  List<UserModel> _getDefaultUsers() {
    return [
      UserModel(
        id: 'user1',
        username: 'Michael Chen',
        email: 'michael@example.com',
        bio: 'Flutter developer passionate about mobile apps.',
        profileImageUrl: 'https://i.pravatar.cc/150?img=1',
        skills: ['Flutter', 'Dart', 'Mobile Development'],
        following: ['user2', 'user3'], // Following Sarah and Alex
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      UserModel(
        id: 'user2',
        username: 'Sarah Johnson',
        email: 'sarah@example.com',
        bio: 'Python enthusiast and data scientist.',
        profileImageUrl: 'https://i.pravatar.cc/150?img=2',
        skills: ['Python', 'Data Science', 'Machine Learning'],
        following: ['user1', 'user4'], // Following Michael and Emma
        createdAt: DateTime.now().subtract(const Duration(days: 25)),
      ),
      UserModel(
        id: 'user3',
        username: 'Alex Rodriguez',
        email: 'alex@example.com',
        bio: 'Full-stack developer with React expertise.',
        profileImageUrl: 'https://i.pravatar.cc/150?img=3',
        skills: ['React', 'JavaScript', 'Node.js'],
        following: ['user1', 'user2'], // Following Michael and Sarah
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
      ),
      UserModel(
        id: 'user4',
        username: 'Emma Davis',
        email: 'emma@example.com',
        bio: 'UI/UX designer creating beautiful experiences.',
        profileImageUrl: 'https://i.pravatar.cc/150?img=4',
        skills: ['UI/UX Design', 'Figma', 'Adobe XD'],
        following: ['user2', 'user3'], // Following Sarah and Alex
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
    ];
  }

  Future<void> addPost(PostModel post) async {
    final prefs = await SharedPreferences.getInstance();
    final currentPosts = await getPosts();
    currentPosts.insert(0, post); // Add to beginning

    final postsJson = jsonEncode(currentPosts.map((p) => p.toJson()).toList());
    await prefs.setString(_postsKey, postsJson);
  }

  Future<void> toggleLike(String postId, String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final currentPosts = await getPosts();

    final postIndex = currentPosts.indexWhere((p) => p.id == postId);
    if (postIndex != -1) {
      final post = currentPosts[postIndex];
      if (post.likes.contains(userId)) {
        post.likes.remove(userId);
      } else {
        post.likes.add(userId);
      }

      final postsJson = jsonEncode(currentPosts.map((p) => p.toJson()).toList());
      await prefs.setString(_postsKey, postsJson);

      // Also toggle like in Firebase
      try {
        await FirebasePostService().togglePostLike(postId, userId);
      } catch (e) {
        print('Error toggling like in Firebase: $e');
      }
    }
  }

  // Mock methods for frontend-only app
  List<ChatModel> getMockChats() {
    return [
      ChatModel(
        id: 'chat1',
        participants: ['current_user', 'user1'],
        lastMessage: 'Hey, how are you?',
        lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
        unreadCount: 1,
      ),
      ChatModel(
        id: 'chat2',
        participants: ['current_user', 'user2'],
        lastMessage: 'Let\'s collaborate on a project!',
        lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
        unreadCount: 0,
      ),
    ];
  }

  Future<List<MessageModel>> getMessages(String chatId) async {
    final chatService = ChatPreferencesService();
    final messages = await chatService.loadMessages(chatId);

    // If no messages stored, initialize with default messages
    if (messages.isEmpty) {
      final defaultMessages = _getDefaultMessages(chatId);
      if (defaultMessages.isNotEmpty) {
        await chatService.saveMessages(chatId, defaultMessages);
        return defaultMessages;
      }
    }

    return messages;
  }

  List<MessageModel> _getDefaultMessages(String chatId) {
    if (chatId == 'chat1') {
      return [
        MessageModel(
          id: 'msg1',
          senderId: 'current_user',
          receiverId: 'user1',
          content: 'Hi Alice!',
          timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
          isRead: true,
        ),
        MessageModel(
          id: 'msg2',
          senderId: 'user1',
          receiverId: 'current_user',
          content: 'Hey, how are you?',
          timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
          isRead: false,
        ),
      ];
    } else if (chatId == 'chat2') {
      return [
        MessageModel(
          id: 'msg3',
          senderId: 'current_user',
          receiverId: 'user2',
          content: 'Hi Bob!',
          timestamp: DateTime.now().subtract(const Duration(hours: 3)),
          isRead: true,
        ),
        MessageModel(
          id: 'msg4',
          senderId: 'user2',
          receiverId: 'current_user',
          content: 'Let\'s collaborate on a project!',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
          isRead: true,
        ),
      ];
    }
    return [];
  }

  // Keep the old method for backward compatibility
  List<MessageModel> getMockMessages(String chatId) {
    return _getDefaultMessages(chatId);
  }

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

    return _getDefaultComments(postId);
  }

  List<CommentModel> _getDefaultComments(String postId) {
    // Return some default comments for demo
    if (postId == '1') {
      return [
        CommentModel(
          id: 'c1',
          postId: postId,
          userId: 'user2',
          username: 'Sarah Johnson',
          content: 'Great tutorial! Very helpful.',
          likes: ['user1'],
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        CommentModel(
          id: 'c2',
          postId: postId,
          userId: 'user3',
          username: 'Alex Rodriguez',
          content: 'Thanks for sharing!',
          likes: [],
          timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
        ),
      ];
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

}
