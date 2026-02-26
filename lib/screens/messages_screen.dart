//messages_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:io';
import '../models/message_model.dart';
import '../models/user_model.dart';
import '../models/chat_model.dart';
import '../services/local_data_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/chat_preferences_service.dart';
import 'chat_screen.dart';
import '../widgets/bottom_navigation_bar.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FirebaseAuthService _authService = FirebaseAuthService();
  String _searchQuery = '';
  bool _isSearching = false;
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    final user = await _authService.getCurrentUser();
    if (mounted) {
      setState(() {
        _currentUser = user;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECE5DD), // WhatsApp background color
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54), // WhatsApp green
        elevation: 0,
        title: _isSearching
            ? Row(
                children: [
                  const Text(
                    "SkillNet",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: "Search",
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                      ),
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    ),
                  ),
                ],
              )
            : const Text(
                "SkillNet",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _searchQuery = '';
                }
              });
            },
            color: Colors.white,
          ),
        ],

      ),
      body: _isSearching
          ? _buildSearchResults()
          : _buildChatsList(showUnreadOnly: false),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNewChatDialog(context),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.message),
      ),
    );
  }

  Widget _buildConversationTile(ChatModel chat) {
    final otherParticipantId = chat.participants.firstWhere(
      (id) => id != 'current_user',
      orElse: () => '',
    );

    return FutureBuilder<UserModel?>(
      future: _getMockUser(otherParticipantId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const ListTile(
            leading: CircleAvatar(child: CircularProgressIndicator()),
            title: Text('Loading...'),
          );
        }

        final user = snapshot.data!;
        final username = user.username;

        return ListTile(
          leading: CircleAvatar(
            radius: 25,
            backgroundColor: Colors.blue,
            child: Text(
              username.isNotEmpty ? username[0].toUpperCase() : 'U',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          title: Text(
            username,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            chat.lastMessage,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: chat.unreadCount > 0 ? Colors.blue : Colors.grey[600],
              fontWeight: chat.unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatTime(chat.lastMessageTime),
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 12,
                ),
              ),
              if (chat.unreadCount > 0)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    chat.unreadCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          onTap: () => _openChat(chat, username),
        );
      },
    );
  }

  Future<UserModel?> _getMockUser(String userId) async {
    final mockUsers = await LocalDataService().getUsers();
    return mockUsers.firstWhere(
      (user) => user.id == userId,
      orElse: () => UserModel(
        id: userId,
        username: 'Unknown User',
        email: 'unknown@example.com',
        bio: 'Mock user',
        profileImageUrl: null,
        skills: [],
        createdAt: DateTime.now(),
      ),
    );
  }

  void _openChat(ChatModel chat, String username) {
    final otherUserId = chat.participants.firstWhere(
      (id) => id != 'current_user',
      orElse: () => '',
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(otherUserId: otherUserId, otherUsername: username),
      ),
    );
  }

  void _startChatWithUser(UserModel user) async {
    final chats = await ChatPreferencesService().loadChats();
    final existingChat = chats.firstWhere(
      (chat) => chat.participants.contains('current_user') && chat.participants.contains(user.id),
      orElse: () => ChatModel(
        id: '',
        participants: [],
        lastMessage: '',
        lastMessageTime: DateTime.now(),
        unreadCount: 0,
      ),
    );

    if (existingChat.id.isNotEmpty) {
      // Open existing chat
      _openChat(existingChat, user.username);
    } else {
      // Create new chat
      final chatId = 'chat_${DateTime.now().millisecondsSinceEpoch}';
      final newChat = ChatModel(
        id: chatId,
        participants: ['current_user', user.id],
        lastMessage: '',
        lastMessageTime: DateTime.now(),
        unreadCount: 0,
      );
      await ChatPreferencesService().createChat(newChat);
      _openChat(newChat, user.username);
    }
  }

  void _showNewChatDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start New Conversation'),
        content: SizedBox(
          width: double.maxFinite,
          child: FutureBuilder<List<UserModel>>(
            future: LocalDataService().getUsers(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return const Center(child: Text('Error loading users'));
              }

              final users = snapshot.data!
                  .where((user) => user.id != 'current_user')
                  .toList();

              return ListView.builder(
                shrinkWrap: true,
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return ListTile(
                    leading: CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.blue,
                      child: Text(
                        user.username.isNotEmpty ? user.username[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(user.username),
                    subtitle: Text(user.bio ?? 'Tap to start chatting'),
                    onTap: () {
                      Navigator.pop(context);
                      _startChatWithUser(user);
                    },
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'now';
    }
  }

  void _showOptionsMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.archive, color: Colors.blue),
              title: const Text('Archived Chats'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to archived chats
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Archived chats coming soon!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Colors.grey),
              title: const Text('Chat Settings'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to chat settings
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Chat settings coming soon!')),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.close, color: Colors.red),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    return FutureBuilder<List<ChatModel>>(
      future: ChatPreferencesService().loadChats(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Error loading conversations'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        return FutureBuilder<List<ChatModel>>(
          future: _filterChatsByName(snapshot.data!),
          builder: (context, filterSnapshot) {
            if (filterSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final chats = filterSnapshot.data!;

            if (chats.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "No chats found",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Try a different search term",
                      style: TextStyle(
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: chats.length,
              itemBuilder: (context, index) {
                return _buildConversationTile(chats[index]);
              },
            );
          },
        );
      },
    );
  }

  Future<List<ChatModel>> _filterChatsByName(List<ChatModel> chats) async {
    if (_searchQuery.isEmpty) return chats;

    final filteredChats = <ChatModel>[];
    for (final chat in chats) {
      final otherParticipantId = chat.participants.firstWhere(
        (id) => id != 'current_user',
        orElse: () => '',
      );
      if (otherParticipantId.isNotEmpty) {
        final user = await _getMockUser(otherParticipantId);
        if (user != null && user.username.toLowerCase().contains(_searchQuery.toLowerCase())) {
          filteredChats.add(chat);
        }
      }
    }
    return filteredChats;
  }

  Widget _buildChatsList({required bool showUnreadOnly}) {
    return FutureBuilder<List<ChatModel>>(
      future: ChatPreferencesService().loadChats(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Error loading conversations'));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final chats = snapshot.data!
            .where((chat) => !showUnreadOnly || chat.unreadCount > 0)
            .toList();

        if (chats.isEmpty) {
          return FutureBuilder<List<UserModel>>(
            future: LocalDataService().getUsers(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (userSnapshot.hasError) {
                return const Center(child: Text('Error loading users'));
              }

              final users = userSnapshot.data!
                  .where((user) => user.id != 'current_user')
                  .toList();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      "Available Users",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final user = users[index];
                        return ListTile(
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundColor: Colors.blue,
                            child: Text(
                              user.username.isNotEmpty ? user.username[0].toUpperCase() : 'U',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(
                            user.username,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            user.bio?.isNotEmpty == true ? user.bio! : 'Tap to start chatting',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          onTap: () => _startChatWithUser(user),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        }

        return ListView.builder(
          itemCount: chats.length,
          itemBuilder: (context, index) {
            return _buildConversationTile(chats[index]);
          },
        );
      },
    );
  }

  Widget _buildStatusTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.camera_alt,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            "No status updates yet",
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Share your status to stay connected",
            style: TextStyle(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCallsTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.call,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            "No call history yet",
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Your call history will appear here",
            style: TextStyle(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
