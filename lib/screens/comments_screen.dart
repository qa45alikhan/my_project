// comment_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/comment_model.dart';
import '../models/user_model.dart';
import '../services/firebase_comment_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/local_comment_service.dart';
import '../services/local_auth_service.dart';

class CommentsScreen extends StatefulWidget {
  final String postId;

  const CommentsScreen({super.key, required this.postId});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final TextEditingController _commentController = TextEditingController();
  final TextEditingController _replyController = TextEditingController();
  final LocalCommentService _localCommentService = LocalCommentService();
  final LocalAuthService _localAuthService = LocalAuthService();
  final FirebaseCommentService _firebaseCommentService = FirebaseCommentService();
  final FirebaseAuthService _firebaseAuthService = FirebaseAuthService();
  List<CommentModel> _comments = [];
  bool _isLoading = true;
  bool _isPosting = false;
  String? _replyingToId;
  UserModel? _currentUser;
  Map<String, UserModel> _usersMap = {};
  Map<String, List<CommentModel>> _repliesMap = {};
  Map<String, bool> _repliesLoadingMap = {};
  StreamSubscription? _commentsSubscription;

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _loadComments();
    
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (mounted) {
        if (user != null) {
          setState(() {
            _currentUser = UserModel(
              id: user.uid,
              email: user.email ?? '',
              username: user.displayName ?? 'User',
              profileImageUrl: user.photoURL,
              createdAt: DateTime.now(),
              skills: [],
            );
          });
        } else {
          setState(() {
            _currentUser = null;
          });
        }
      }
    });
  }

  Future<void> _loadCurrentUser() async {
    try {
      final user = await _firebaseAuthService.getCurrentUser();
      final firebaseUser = FirebaseAuth.instance.currentUser;
      
      if (mounted) {
        setState(() {
          if (user != null && firebaseUser != null && user.id == firebaseUser.uid) {
            _currentUser = user;
          } else if (firebaseUser != null) {
            _currentUser = UserModel(
              id: firebaseUser.uid,
              email: firebaseUser.email ?? '',
              username: firebaseUser.displayName ?? 'User',
              profileImageUrl: firebaseUser.photoURL,
              createdAt: DateTime.now(),
              skills: [],
            );
          } else {
            _currentUser = null;
          }
        });
      }
    } catch (e) {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser != null && mounted) {
        setState(() {
          _currentUser = UserModel(
            id: firebaseUser.uid,
            email: firebaseUser.email ?? '',
            username: firebaseUser.displayName ?? 'User',
            profileImageUrl: firebaseUser.photoURL,
            createdAt: DateTime.now(),
            skills: [],
          );
        });
      }
    }
  }

  Future<void> _loadComments() async {
    try {
      _commentsSubscription = _firebaseCommentService.getComments(widget.postId).listen(
        (comments) {
          if (mounted) {
            setState(() {
              _comments = comments;
              _isLoading = false;
            });
            
            for (var comment in comments) {
              _loadRepliesForComment(comment.id);
            }
          }
        },
        onError: (error) async {
          try {
            final localComments = await _localCommentService.getComments(widget.postId);
            if (mounted) {
              setState(() {
                _comments = localComments;
                _isLoading = false;
              });
            }
          } catch (localError) {
            print('Error loading from local: $localError');
          }

          if (mounted) {
            setState(() {
              _isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error loading comments: ${error.toString()}')),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadRepliesForComment(String commentId) async {
    if (_repliesLoadingMap[commentId] == true) return;
    
    _repliesLoadingMap[commentId] = true;
    
    try {
      final replies = await _firebaseCommentService.getReplies(commentId).first;
      if (mounted) {
        setState(() {
          _repliesMap[commentId] = replies;
          _repliesLoadingMap[commentId] = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _repliesLoadingMap[commentId] = false;
        });
      }
    }
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a comment')),
      );
      return;
    }

    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please log in to comment')),
        );
      }
      return;
    }

    if (_currentUser == null) {
      setState(() {
        _currentUser = UserModel(
          id: firebaseUser.uid,
          email: firebaseUser.email ?? '',
          username: firebaseUser.displayName ?? 'User',
          profileImageUrl: firebaseUser.photoURL,
          createdAt: DateTime.now(),
          skills: [],
        );
      });
    }

    setState(() {
      _isPosting = true;
    });

    final comment = CommentModel(
      id: '',
      postId: widget.postId,
      userId: _currentUser!.id,
      username: _currentUser!.username,
      content: _commentController.text.trim(),
      likes: [],
      timestamp: DateTime.now(),
    );

    try {
      await _firebaseCommentService.addComment(comment);
      _commentController.clear();
      if (mounted) {
        setState(() {
          _isPosting = false;
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Comment posted successfully')),
      );
    } catch (firebaseError) {
      try {
        await _localCommentService.addComment(comment);
      } catch (localError) {
        print('Error saving locally: $localError');
      }
      if (mounted) {
        setState(() {
          _isPosting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to post comment: ${firebaseError.toString()}')),
        );
      }
    }
  }

  Future<void> _addReply(String commentId) async {
    if (_replyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a reply')),
      );
      return;
    }

    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please log in to reply')),
        );
      }
      return;
    }

    final reply = CommentModel(
      id: '',
      postId: widget.postId,
      userId: _currentUser?.id ?? firebaseUser.uid,
      username: _currentUser?.username ?? firebaseUser.displayName ?? 'User',
      content: _replyController.text.trim(),
      likes: [],
      timestamp: DateTime.now(),
    );

    try {
      await _firebaseCommentService.addReply(commentId, reply);
      _replyController.clear();
      setState(() => _replyingToId = null);
      _loadRepliesForComment(commentId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reply posted successfully')),
      );
    } catch (firebaseError) {
      try {
        _localCommentService.addReply(commentId, reply);
      } catch (localError) {
        print('Error saving reply locally: $localError');
      }
      if (mounted) {
        setState(() => _replyingToId = null);
      }
    }
  }

  Future<void> _toggleLike(String commentId, {bool isReply = false, String? replyId}) async {
    if (_currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to like')),
      );
      return;
    }

    try {
      if (isReply && replyId != null) {
        await _localCommentService.toggleReplyLike(commentId, replyId, _currentUser!.id);
        try {
          await _firebaseCommentService.toggleReplyLike(commentId, replyId, _currentUser!.id);
        } catch (e) {
          print('Error toggling reply like in Firebase: $e');
        }
      } else {
        await _localCommentService.toggleCommentLike(commentId, _currentUser!.id);
        try {
          await _firebaseCommentService.toggleCommentLike(commentId, _currentUser!.id);
        } catch (e) {
          print('Error toggling comment like in Firebase: $e');
        }
      }
    } catch (e) {
      print('Error toggling like: $e');
    }
  }

  Widget _buildRepliesSection(String commentId) {
    final isLoading = _repliesLoadingMap[commentId] == true;
    final replies = _repliesMap[commentId] ?? [];

    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.only(left: 56, top: 8),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (replies.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(left: 56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: replies
            .map((reply) => _buildComment(reply, isReply: true, parentCommentId: commentId))
            .toList(),
      ),
    );
  }

  Widget _buildComment(CommentModel comment, {bool isReply = false, String? parentCommentId}) {
    final user = _usersMap[comment.userId];
    final profileImageUrl = user?.profileImageUrl?.isNotEmpty == true
        ? user!.profileImageUrl!
        : 'https://i.pravatar.cc/150?img=${comment.userId.hashCode % 10}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: CircleAvatar(
            radius: 20,
            backgroundImage: CachedNetworkImageProvider(profileImageUrl),
            backgroundColor: Colors.grey[200],
            child: user?.profileImageUrl == null
                ? Text(
                    comment.username.isNotEmpty ? comment.username[0].toUpperCase() : 'U',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  )
                : null,
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  comment.username,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                DateFormat('MMM d').format(comment.timestamp),
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              comment.content,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          trailing: SizedBox(
            width: isReply ? 80 : 120,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    comment.likes.contains(_currentUser?.id ?? '')
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: comment.likes.contains(_currentUser?.id ?? '')
                        ? Colors.red
                        : Colors.grey,
                    size: 18,
                  ),
                  onPressed: () => _toggleLike(
                    isReply ? (parentCommentId ?? comment.id) : comment.id,
                    isReply: isReply,
                    replyId: isReply ? comment.id : null,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 4),
                Text(
                  '${comment.likes.length}',
                  style: const TextStyle(fontSize: 12),
                ),
                if (!isReply) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => setState(() => _replyingToId = comment.id),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(40, 30),
                    ),
                    child: Text(
                      'Reply',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: isReply ? 4 : 8,
          ),
          dense: true,
        ),
        if (_replyingToId == comment.id)
          Padding(
            padding: EdgeInsets.only(
              left: isReply ? 48 : 72,
              right: 16,
              bottom: 8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _replyController,
                    decoration: InputDecoration(
                      hintText: 'Write a reply...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                    maxLines: 3,
                    minLines: 1,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).primaryColor,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                    onPressed: () => _addReply(comment.id),
                  ),
                ),
              ],
            ),
          ),
        if (!isReply) _buildRepliesSection(comment.id),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comments'),
        actions: [
          if (_currentUser != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: CircleAvatar(
                radius: 16,
                backgroundImage: _currentUser!.profileImageUrl != null
                    ? CachedNetworkImageProvider(_currentUser!.profileImageUrl!)
                    : null,
                child: _currentUser!.profileImageUrl == null
                    ? Text(
                        _currentUser!.username.isNotEmpty ? _currentUser!.username[0].toUpperCase() : 'U',
                        style: const TextStyle(fontSize: 12),
                      )
                    : null,
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _comments.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.comment_outlined, size: 60, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'No comments yet',
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                            Text(
                              'Be the first to comment!',
                              style: TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 8),
                        itemCount: _comments.length,
                        itemBuilder: (context, index) {
                          return _buildComment(_comments[index]);
                        },
                      ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (_currentUser == null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.orange[800]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Log in to comment',
                            style: TextStyle(
                              color: Colors.orange[800],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundImage: _currentUser!.profileImageUrl != null
                            ? CachedNetworkImageProvider(_currentUser!.profileImageUrl!)
                            : null,
                        child: _currentUser!.profileImageUrl == null
                            ? Text(
                                _currentUser!.username.isNotEmpty ? _currentUser!.username[0].toUpperCase() : 'U',
                                style: const TextStyle(fontSize: 12),
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          decoration: InputDecoration(
                            hintText: 'Add a comment...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            suffixIcon: _isPosting
                                ? const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    ),
                                  )
                                : IconButton(
                                    icon: Icon(
                                      Icons.send,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                    onPressed: _addComment,
                                  ),
                          ),
                          maxLines: 3,
                          minLines: 1,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _commentsSubscription?.cancel();
    _commentController.dispose();
    _replyController.dispose();
    super.dispose();
  }
}
