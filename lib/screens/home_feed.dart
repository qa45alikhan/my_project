// home_feed.dart (Complete with Instagram-style UI and Drawer)
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/local_data_service.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../models/reaction_model.dart';
import '../screens/comments_screen.dart';
import '../screens/create_post_screen.dart';
import '../screens/login_screen.dart';
import '../screens/messages_screen.dart';
import '../screens/post_details_screen.dart';
import '../screens/profile_screen.dart';

import '../screens/search_screen.dart';
import '../screens/settings_screen.dart';
import '../services/firebase_auth_service.dart';
import '../services/firebase_follow_service.dart';
import '../services/firebase_share_service.dart';
import '../services/local_auth_service.dart';
import '../screens/notifications_screen.dart';
import '../services/local_notification_service.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';
import '../widgets/bottom_navigation_bar.dart';

class VideoPlayerWidget extends StatefulWidget {
  final String videoPath;

  const VideoPlayerWidget({super.key, required this.videoPath});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(File(widget.videoPath))
      ..initialize().then((_) {
        setState(() {});
      });
    _controller.addListener(() {
      if (_controller.value.isPlaying != _isPlaying) {
        setState(() {
          _isPlaying = _controller.value.isPlaying;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _togglePlayPause,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _controller.value.isInitialized
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller.value.size?.width ?? 1,
                    height: _controller.value.size?.height ?? 1,
                    child: VideoPlayer(_controller),
                  ),
                )
              : const Center(child: CircularProgressIndicator()),
          if (!_isPlaying && _controller.value.isInitialized)
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 40,
              ),
            ),
        ],
      ),
    );
  }
}

class InstagramStylePostCard extends StatelessWidget {
  final PostModel post;
  final UserModel? user;
  final bool isFollowing;
  final VoidCallback onFollowToggle;
  final VoidCallback onLikeToggle;
  final VoidCallback onCommentPressed;
  final VoidCallback onSharePressed;
  final int likesCount;
  final int commentsCount;
  final String timeAgo;

  const InstagramStylePostCard({
    super.key,
    required this.post,
    required this.user,
    required this.isFollowing,
    required this.onFollowToggle,
    required this.onLikeToggle,
    required this.onCommentPressed,
    required this.onSharePressed,
    required this.likesCount,
    required this.commentsCount,
    required this.timeAgo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post Header (Matches the image exactly)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                // Profile Image with gradient border (matches the image)
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Colors.purple.shade300,
                        Colors.blue.shade300,
                        Colors.green.shade300,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(2.0),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        image: user?.profileImageUrl != null &&
                                user!.profileImageUrl!.isNotEmpty
                            ? (user!.profileImageUrl!.startsWith('local://')
                                ? DecorationImage(
                                    image: FileImage(
                                      File(user!.profileImageUrl!.substring(7)),
                                    ),
                                    fit: BoxFit.cover,
                                  )
                                : DecorationImage(
                                    image: NetworkImage(user!.profileImageUrl!),
                                    fit: BoxFit.cover,
                                  ))
                            : null,
                      ),
                      child: user?.profileImageUrl == null ||
                              user!.profileImageUrl!.isEmpty
                          ? Center(
                              child: Text(
                                post.username.isNotEmpty
                                    ? post.username[0].toUpperCase()
                                    : 'U',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Username and time info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.username,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Posted in sub • $timeAgo',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Follow button (matches image style)
                GestureDetector(
                  onTap: onFollowToggle,
                  child: Container(
                    width: 70,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isFollowing ? Colors.white : Colors.black,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isFollowing ? Colors.grey.shade400 : Colors.black,
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        isFollowing ? 'Following' : 'Follow',
                        style: TextStyle(
                          color: isFollowing ? Colors.black : Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Post Content (Exact text from image)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
            child: Text(
              post.description.isNotEmpty 
                  ? post.description 
                  : "Discover adventure in photography's speakers or serenity province's shorimists - annual",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade800,
                height: 1.4,
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Post Media (if exists)
          if (post.imageUrl != null || post.videoUrl != null)
            Container(
              width: double.infinity,
              height: 400,
              color: Colors.grey.shade200,
              child: Center(
                child: post.imageUrl != null
                    ? post.imageUrl!.startsWith('http')
                        ? CachedNetworkImage(
                            imageUrl: post.imageUrl!,
                            width: double.infinity,
                            height: 400,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              height: 400,
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              height: 400,
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.error),
                            ),
                          )
                        : Image.file(
                            File(post.imageUrl!),
                            width: double.infinity,
                            height: 400,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              height: 400,
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.error),
                            ),
                          )
                    : post.videoUrl != null
                        ? post.videoUrl!.startsWith('http')
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.play_arrow,
                                      size: 60,
                                      color: Colors.white,
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      'Network Video',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : VideoPlayerWidget(videoPath: post.videoUrl!)
                        : Icon(
                            Icons.image,
                            size: 50,
                            color: Colors.grey.shade400,
                          ),
              ),
            ),

          // Post Actions (like, comment, share)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Action buttons row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // Like button
                        GestureDetector(
                          onTap: onLikeToggle,
                          child: Row(
                            children: [
                              Icon(
                                Icons.favorite_border,
                                size: 22,
                                color: Colors.grey.shade700,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$likesCount',
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Comment button
                        GestureDetector(
                          onTap: onCommentPressed,
                          child: Row(
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 22,
                                color: Colors.grey.shade700,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$commentsCount',
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    // Share button
                    GestureDetector(
                      onTap: onSharePressed,
                      child: Icon(
                        Icons.send_outlined,
                        size: 22,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Divider between posts
          Container(
            height: 8,
            color: Colors.grey.shade100,
          ),
        ],
      ),
    );
  }
}

class HomeFeed extends StatefulWidget {
  const HomeFeed({super.key});

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final LocalDataService _dataService = LocalDataService();
  final ScrollController _scrollController = ScrollController();
  final FirebaseAuthService _authService = FirebaseAuthService();
  final FirebaseFollowService _followService = FirebaseFollowService();
  final FirebaseShareService _shareService = FirebaseShareService();
  final LocalNotificationService _notificationService =
      LocalNotificationService();
  late TabController _tabController;

  List<PostModel> _skillBasedPosts = [];
  List<PostModel> _followingPosts = [];
  List<PostModel> _recommendedPosts = [];

  bool _isLoading = true;
  int _selectedTab = 0; // 0: Discover, 1: Following, 2: Skills

  List<String> _userSkills = [];
  List<String> _userFollowing = [];
  int _unreadNotificationCount = 0;
  UserModel? _currentUser;
  Map<String, UserModel> _userMap = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: _selectedTab);
    _tabController.addListener(() {
      setState(() => _selectedTab = _tabController.index);
    });
    _loadUserDataAndPosts();
    _scrollController.addListener(_scrollListener);
  }

  Future<void> _loadUserDataAndPosts() async {
    try {
      // Load current user data
      final currentUser = await _authService.getCurrentUser();
      if (currentUser != null) {
        _currentUser = currentUser;
        _userSkills = currentUser.skills;

        // Load following list from Firebase
        _userFollowing = await _followService.getFollowing(currentUser.id);
      }

      // Load all posts
      final allPosts = await _dataService.getPosts();
      final allUsers = await _dataService.getUsers();

      // Load unread notification count
      final unreadCount = await _notificationService.getUnreadCount();

      // Create user map for profile images (map post.userId to user)
      _userMap = {for (var user in allUsers) user.id: user};

      // Include current user in the map if not already present
      if (currentUser != null) {
        _userMap[currentUser.id] = currentUser;
        // Also map 'current_user' to the current user for default posts
        _userMap['current_user'] = currentUser;
      }

      // Categorize posts
      if (mounted) {
        setState(() {
          _unreadNotificationCount = unreadCount;
          _categorizePosts(allPosts, allUsers);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error loading feed: $e')));
      }
    }
  }

  void _categorizePosts(List<PostModel> allPosts, List<UserModel> allUsers) {
    // Create a map from userId to username for following logic
    final userIdToUsername = {for (var user in allUsers) user.id: user.username};
    final currentUserId = _currentUser?.id ?? 'current_user'; // Use actual current user ID

    // Skills-based posts (matching user's skills)
    _skillBasedPosts = allPosts.where((post) {
      return _userSkills.any((skill) =>
          post.skillTag.toLowerCase().contains(skill.toLowerCase()) ||
          post.description.toLowerCase().contains(skill.toLowerCase()));
    }).toList();

    // If no skill-based posts, show all posts that have skills
    if (_skillBasedPosts.isEmpty) {
      _skillBasedPosts = allPosts.where((post) => post.skillTag.isNotEmpty).toList();
    }

    // Following posts (using actual following list)
    _followingPosts = allPosts.where((post) {
      return _userFollowing.contains(post.userId);
    }).toList();

    // If no following posts, show posts from other users
    if (_followingPosts.isEmpty) {
      _followingPosts = allPosts.where((post) =>
          post.userId != currentUserId && post.userId != 'current_user').toList();
    }

    // Recommended posts (mix of trending, new, and user's own posts)
    _recommendedPosts = allPosts.where((post) {
      return post.reactions.length >= 2 || // Trending
          DateTime.now().difference(post.timestamp).inHours < 24 || // Recent
          post.userId == currentUserId; // User's own posts
    }).toList();

    // If no posts match the recommended criteria, show all posts in discover tab
    if (_recommendedPosts.isEmpty) {
      _recommendedPosts = List.from(allPosts);
    }
  }

  Future<void> _onRefresh() async {
    await _loadUserDataAndPosts();
  }

  Future<void> _toggleReaction(PostModel post, String emoji) async {
    final currentUserId = _currentUser?.id ?? 'current_user';
    try {
      await _dataService.toggleReaction(post.id, currentUserId, emoji);
      setState(() {
        final existingReactionIndex =
            post.reactions.indexWhere((r) => r.userId == currentUserId);
        if (existingReactionIndex != -1) {
          if (post.reactions[existingReactionIndex].emoji == emoji) {
            post.reactions.removeAt(existingReactionIndex);
          } else {
            post.reactions[existingReactionIndex] = ReactionModel(
              userId: currentUserId,
              emoji: emoji,
              timestamp: DateTime.now(),
            );
          }
        } else {
          post.reactions.add(ReactionModel(
            userId: currentUserId,
            emoji: emoji,
            timestamp: DateTime.now(),
          ));
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error toggling reaction: $e')));
    }
  }

  void _showReactionPicker(PostModel post) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        final emojis = ['👍', '❤️', '😊', '😮', '😢', '😡'];
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('React to this post',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: emojis.map((emoji) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      _toggleReaction(post, emoji);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade100,
                      ),
                      child: Text(emoji, style: const TextStyle(fontSize: 24)),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _toggleFollow(String userId) async {
    try {
      final currentUser = await _authService.getCurrentUser();
      if (currentUser != null && currentUser.id != userId) {
        // Check if already following
        final isFollowing = _userFollowing.contains(userId);

        if (isFollowing) {
          // Unfollow using Firebase
          await _followService.unfollowUser(currentUser.id, userId);
          setState(() {
            _userFollowing.remove(userId);
          });
        } else {
          // Follow using Firebase
          await _followService.followUser(currentUser.id, userId);
          setState(() {
            _userFollowing.add(userId);
          });
        }

        // Refresh the feed to show updated follow status
        await _loadUserDataAndPosts();
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error toggling follow: $e')));
    }
  }

  Future<void> _toggleLike(PostModel post) async {
    final currentUserId = _currentUser?.id ?? 'current_user';
    try {
      await _dataService.toggleLike(post.id, currentUserId);
      setState(() {
        if (post.likes.contains(currentUserId)) {
          post.likes.remove(currentUserId);
        } else {
          post.likes.add(currentUserId);
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error toggling like: $e')));
    }
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'Now';
    }
  }

  Widget _buildSkillsHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      color: Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Skills Feed',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Content matching your skills: ${_userSkills.join(', ')}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lightbulb_outline,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<PostModel> _getCurrentPosts() {
    switch (_selectedTab) {
      case 0:
        return _recommendedPosts;
      case 1:
        return _followingPosts;
      case 2:
        return _skillBasedPosts;
      default:
        return _recommendedPosts;
    }
  }

  Widget _buildFeedTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicatorColor: Colors.black,
        labelColor: Colors.black,
        unselectedLabelColor: Colors.grey,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 14,
        ),
        tabs: const [
          Tab(text: 'Discover'),
          Tab(text: 'Following'),
          Tab(text: 'Skills'),
        ],
      ),
    );
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      // Load more posts
      _loadMorePosts();
    }
  }

  Future<void> _loadMorePosts() async {
    // Implement pagination here
    await Future.delayed(const Duration(seconds: 1));
  }

  void _sharePost(PostModel post) async {
    try {
      final currentUser = await _authService.getCurrentUser();
      if (currentUser != null) {
        // Share using Firebase service (stores share event and uses native share)
        await _shareService.sharePostNative(
          post,
          currentUser.id,
          currentUser.username,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to share post: $e'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _handleLogout() async {
    await _authService.clearUserData();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome to SkillNet!'),
            SizedBox(height: 8),
            Text('• Share your skills and learn from others'),
            Text('• Create posts about your expertise'),
            Text('• Follow skilled users in your areas of interest'),
            Text('• Use the search to find specific skills'),
            SizedBox(height: 16),
            Text('For support, contact us at support@skillnet.com'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About SkillNet'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: 1.0.0'),
            SizedBox(height: 8),
            Text('SkillNet is a social platform for sharing and learning skills.'),
            SizedBox(height: 16),
            Text('© 2024 SkillNet Team'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.purple.shade400],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: (_currentUser?.profileImageUrl == null || _currentUser!.profileImageUrl!.isEmpty) ? Colors.blue.shade400 : Colors.white,
                  backgroundImage: _currentUser?.profileImageUrl != null && _currentUser!.profileImageUrl!.isNotEmpty
                      ? (_currentUser!.profileImageUrl!.startsWith('local://')
                          ? FileImage(File(_currentUser!.profileImageUrl!.substring(7))) as ImageProvider<Object>
                          : NetworkImage(_currentUser!.profileImageUrl!) as ImageProvider<Object>)
                      : null,
                  child: (_currentUser?.profileImageUrl == null || _currentUser!.profileImageUrl!.isEmpty)
                      ? Text(
                          _currentUser?.username.isNotEmpty == true
                              ? _currentUser!.username[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 10),
                Text(
                  '${_currentUser?.username ?? 'User'}, Welcome to SkillNet',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Navigation Section
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              // Already on home screen
            },
          ),
          ListTile(
            leading: const Icon(Icons.search),
            title: const Text('Search'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_none),
            title: const Text('Notifications'),
            trailing: _unreadNotificationCount > 0
                ? Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      _unreadNotificationCount > 99 ? '99+' : _unreadNotificationCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : null,
            onTap: () {
              Navigator.pop(context); // Close drawer
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.message_outlined),
            title: const Text('Messages'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MessagesScreen()),
              );
            },
          ),
          const Divider(),
          // Content Section
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Create Post'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CreatePostScreen()),
              );
            },
          ),
          const Divider(),
          // Account Section
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & Support'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              _showHelpDialog();
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              _showAboutDialog();
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context); // Close drawer
              _handleLogout();
            },
          ),
        ],
      ),
    );
  }

  // Helper method to create drawer items
  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = Colors.black,
    Color textColor = Colors.black,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
        ),
      ),
      onTap: onTap,
    );
  }

  PreferredSizeWidget _buildSkillsBasedAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.menu, size: 28, color: Colors.black),
        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.lightbulb_outline,
            color: Colors.amber,
            size: 24,
          ),
          const SizedBox(width: 8),
          Text(
            'SkillNet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ],
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none, size: 28, color: Colors.black),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const NotificationsScreen()),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.send_outlined, size: 28, color: Colors.black),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MessagesScreen()),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserModel?>(
      stream: LocalAuthService().authStateChanges,
      builder: (context, snapshot) {
        final currentUser = snapshot.data;
        if (currentUser != null && (_currentUser == null || currentUser.id != _currentUser!.id || currentUser.profileImageUrl != _currentUser!.profileImageUrl)) {
          _currentUser = currentUser;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _loadUserDataAndPosts();
          });
        }
        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: Colors.white,
          appBar: _buildSkillsBasedAppBar(),
          drawer: _buildDrawer(),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: Column(
                    children: [
                      // Feed Tabs
                      _buildFeedTabBar(),

                      // Skills Header (only for skills tab)
                      if (_selectedTab == 2) _buildSkillsHeader(),

                      // Feed Content
                      Expanded(
                        child: ListView(
                          controller: _scrollController,
                          children: [
                            // Display posts based on selected tab using InstagramStylePostCard
                            ..._getCurrentPosts().map((post) {
                              final user = _userMap[post.userId];
                              final isFollowing = _userFollowing.contains(post.userId);
                              final timeAgo = _formatTime(post.timestamp);

                              return InstagramStylePostCard(
                                key: ValueKey('${post.id}_$isFollowing'),
                                post: post,
                                user: user,
                                isFollowing: isFollowing,
                                onFollowToggle: () => _toggleFollow(post.userId),
                                onLikeToggle: () => _toggleLike(post),
                                onCommentPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CommentsScreen(postId: post.id),
                                    ),
                                  );
                                },
                                onSharePressed: () => _sharePost(post),
                                likesCount: post.likes.length,
                                commentsCount: post.comments.length,
                                timeAgo: timeAgo,
                              );
                            }),

                            // Empty State
                            if (_getCurrentPosts().isEmpty)
                              _buildEmptyState(
                                _selectedTab == 0
                                    ? 'No recommended posts yet'
                                    : _selectedTab == 1
                                        ? 'You\'re not following anyone yet'
                                        : 'No posts match your skills',
                                _selectedTab == 0
                                    ? 'Follow users or add more skills to see content'
                                    : _selectedTab == 1
                                        ? 'Follow skilled users to see their posts'
                                        : 'Add more skills to your profile to see relevant content',
                              ),

                            // Load More Indicator
                            if (_getCurrentPosts().isNotEmpty &&
                                _getCurrentPosts().length > 5)
                              const Padding(
                                padding: EdgeInsets.all(20),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CreatePostScreen()),
              );
              // Refresh feed if post was created
              if (result == true) {
                _loadUserDataAndPosts();
              }
            },
            backgroundColor: Colors.blue,
            child: const Icon(Icons.add, color: Colors.white),
          ),
          bottomNavigationBar: const SkillNetBottomNavigationBar(currentIndex: 0),
        );
      },
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }
}