//search_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../services/local_data_service.dart';
import './profile_screen.dart';
import '../widgets/bottom_navigation_bar.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  String _searchQuery = '';
  final List<PostModel> _searchResults = [];
  final bool _isSearching = false;

  final List<String> _trendingSkills = [
    'Flutter', 'Python', 'JavaScript', 'React', 'Node.js', 'Data Science',
    'Machine Learning', 'UI/UX Design', 'Mobile Development', 'Web Development',
    'Graphic Design', 'Photography', 'Video Editing', 'Marketing', 'Business'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          decoration: InputDecoration(
            hintText: "Search skills, users, or posts...",
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: _clearSearch,
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(25),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.grey[100],
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
          ),
        ),
      ),
      body: _searchQuery.isEmpty
          ? _buildTrendingContent()
          : _buildSearchResultsWithTabs(),
      bottomNavigationBar: const SkillNetBottomNavigationBar(currentIndex: 1),
    );
  }

  Widget _buildTrendingContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Trending Skills",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _trendingSkills.map((skill) => _buildSkillChip(skill)).toList(),
          ),
          const SizedBox(height: 32),
          const Text(
            "Popular Posts",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<PostModel>>(
            future: LocalDataService().getPosts(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Error loading posts'));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final posts = snapshot.data ?? [];

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  return _buildPostCard(posts[index]);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSkillChip(String skill) {
    return InkWell(
      onTap: () {
        _searchController.text = skill;
        _onSearchChanged(skill);
      },
      child: Chip(
        label: Text(skill),
        backgroundColor: Colors.blue[50],
        labelStyle: const TextStyle(color: Colors.blue),
        elevation: 2,
      ),
    );
  }

  Widget _buildSearchResults() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildPostsSearch(),
        _buildUsersSearch(),
        _buildSkillsSearch(),
      ],
    );
  }

  Widget _buildSearchResultsWithTabs() {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Posts"),
            Tab(text: "Users"),
          ],
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blue,
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildPostsSearch(),
              _buildUsersSearch(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPostsSearch() {
    return FutureBuilder<List<PostModel>>(
      future: LocalDataService().getPosts(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Error searching posts'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allPosts = snapshot.data ?? [];
        final posts = allPosts.where((post) =>
            post.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            post.skillTag.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            post.username.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

        if (posts.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  "No posts found",
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                Text(
                  "Try searching with different keywords",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: posts.length,
          itemBuilder: (context, index) {
            return _buildPostCard(posts[index]);
          },
        );
      },
    );
  }

  Widget _buildUsersSearch() {
    return FutureBuilder<List<UserModel>>(
      future: LocalDataService().getUsers(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Error searching users'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allUsers = snapshot.data ?? [];
        final users = allUsers.where((user) =>
            (user.username ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (user.bio ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
            (user.skills ?? []).any((skill) => skill.toLowerCase().contains(_searchQuery.toLowerCase())))
            .toList();

        if (users.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_search, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  "No users found",
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return ListTile(
              leading: CircleAvatar(
                radius: 25,
                backgroundColor: Colors.blue,
                backgroundImage: user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty
                    ? (user.profileImageUrl!.startsWith('local://')
                        ? FileImage(File(user.profileImageUrl!.substring(7))) as ImageProvider<Object>
                        : NetworkImage(user.profileImageUrl!) as ImageProvider<Object>)
                    : null,
                child: user.profileImageUrl == null || user.profileImageUrl!.isEmpty
                    ? Text(
                        user.username.isNotEmpty ? user.username[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
              title: Text(user.username ?? 'Unknown User'),
              subtitle: Text(user.bio ?? 'No bio'),
              trailing: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProfileScreen(userId: user.id),
                    ),
                  );
                },
                child: const Text("View Profile"),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSkillsSearch() {
    return ListView.builder(
      itemCount: _trendingSkills.length,
      itemBuilder: (context, index) {
        final skill = _trendingSkills[index];
        return ListTile(
          leading: const Icon(Icons.lightbulb, color: Colors.blue),
          title: Text(skill),
          subtitle: const Text("Skill category"),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () {
            // Navigate to skill-specific feed
            _searchController.text = skill;
            _onSearchChanged(skill);
            _tabController.animateTo(0);
          },
        );
      },
    );
  }

  Widget _buildPostCard(PostModel post) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Info Row
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.blue,
                child: Text(
                  post.username.isNotEmpty ? post.username[0].toUpperCase() : 'U',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(post.username, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(post.skillTag, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
              const Spacer(),
              Text(
                _formatTimestamp(post.timestamp),
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            post.description,
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 10),

          // Post Media
          if (post.imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: post.imageUrl!.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: post.imageUrl!,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 200,
                        color: Colors.grey[300],
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 200,
                        color: Colors.grey[300],
                        child: const Icon(Icons.error),
                      ),
                    )
                  : Image.file(
                      File(post.imageUrl!),
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 200,
                        color: Colors.grey[300],
                        child: const Icon(Icons.error),
                      ),
                    ),
            ),

          const SizedBox(height: 12),

          // Like Count
          Row(
            children: [
              const Icon(Icons.favorite, color: Colors.red, size: 16),
              const SizedBox(width: 4),
              Text('${post.likes.length} likes', style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ],
      ),
    );
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }
}
