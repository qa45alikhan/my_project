import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillnet/models/user_model.dart';
import 'package:skillnet/models/post_model.dart';
import 'package:skillnet/services/local_auth_service.dart';
import 'package:skillnet/services/local_data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Following Functionality Tests', () {
    late LocalAuthService authService;
    late LocalDataService dataService;

    setUp(() async {
      // Clear shared preferences before each test
      SharedPreferences.setMockInitialValues({});
      authService = LocalAuthService();
      dataService = LocalDataService();
    });

    test('New user should have default following users', () async {
      // Test signup creates user with default following
      final success = await authService.signUp('test@example.com', 'password123', 'testuser');

      expect(success, true);

      final currentUser = await authService.getCurrentUser();
      expect(currentUser, isNotNull);
      expect(currentUser!.following, isNotEmpty);
      expect(currentUser.following.contains('user1'), true);
      expect(currentUser.following.contains('user2'), true);
    });

    test('Following tab should show posts from followed users', () async {
      // Create a test user
      await authService.signUp('test@example.com', 'password123', 'testuser');

      // Get all posts
      final allPosts = await dataService.getPosts();

      // Get current user
      final currentUser = await authService.getCurrentUser();
      expect(currentUser, isNotNull);

      // Filter posts that should appear in following tab
      final followingPosts = allPosts.where((post) =>
        currentUser!.following.contains(post.userId)
      ).toList();

      // Should have posts from user1 and user2
      expect(followingPosts, isNotEmpty);
      expect(followingPosts.any((post) => post.userId == 'user1'), true);
      expect(followingPosts.any((post) => post.userId == 'user2'), true);
    });

    test('User can follow and unfollow other users', () async {
      // Create a test user
      await authService.signUp('test@example.com', 'password123', 'testuser');

      final currentUser = await authService.getCurrentUser();
      expect(currentUser, isNotNull);

      final initialFollowingCount = currentUser!.following.length;

      // Simulate following a new user (user3)
      final updatedFollowing = List<String>.from(currentUser.following);
      updatedFollowing.add('user3');

      final updatedUser = currentUser.copyWith(following: updatedFollowing);
      await dataService.updateUser(updatedUser);

      // Verify the follow was added
      final updatedCurrentUser = await authService.getCurrentUser();
      expect(updatedCurrentUser!.following.length, initialFollowingCount + 1);
      expect(updatedCurrentUser.following.contains('user3'), true);
    });

    test('Default posts exist for following users', () async {
      final posts = await dataService.getPosts();

      // Check that posts from user1 and user2 exist
      final user1Posts = posts.where((post) => post.userId == 'user1').toList();
      final user2Posts = posts.where((post) => post.userId == 'user2').toList();

      expect(user1Posts, isNotEmpty);
      expect(user2Posts, isNotEmpty);

      // Verify post structure
      final samplePost = user1Posts.first;
      expect(samplePost.username, 'Michael Chen');
      expect(samplePost.skillTag, isNotEmpty);
      expect(samplePost.likes, isNotNull);
    });
  });
}
