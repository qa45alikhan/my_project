import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/message_model.dart';
import '../models/chat_model.dart';
import '../models/reaction_model.dart';
import 'firebase_message_service.dart';

class ChatPreferencesService {
  static const String _chatsKey = 'chats';
  static const String _messagesKey = 'messages';

  Future<void> saveChats(List<ChatModel> chats) async {
    final prefs = await SharedPreferences.getInstance();
    final chatsJson = chats.map((chat) => chat.toJson()).toList();
    await prefs.setString(_chatsKey, jsonEncode(chatsJson));
  }

  Future<List<ChatModel>> loadChats() async {
    final prefs = await SharedPreferences.getInstance();
    final chatsString = prefs.getString(_chatsKey);
    if (chatsString == null) return [];

    final chatsJson = jsonDecode(chatsString) as List;
    return chatsJson.map((json) => ChatModel.fromJson(json)).toList();
  }

  Future<void> saveMessages(String chatId, List<MessageModel> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final messagesJson = messages.map((message) => message.toJson()).toList();
    await prefs.setString('${_messagesKey}_$chatId', jsonEncode(messagesJson));
  }

  Future<List<MessageModel>> loadMessages(String chatId) async {
    final prefs = await SharedPreferences.getInstance();
    final messagesString = prefs.getString('${_messagesKey}_$chatId');
    if (messagesString == null) return [];

    final messagesJson = jsonDecode(messagesString) as List;
    return messagesJson.map((json) => MessageModel.fromJson(json)).toList();
  }

  Future<void> addMessage(String chatId, MessageModel message) async {
    final messages = await loadMessages(chatId);
    messages.add(message);
    await saveMessages(chatId, messages);

    // Update chat's last message and timestamp
    final chats = await loadChats();
    final chatIndex = chats.indexWhere((chat) => chat.id == chatId);
    if (chatIndex != -1) {
      chats[chatIndex] = chats[chatIndex].copyWith(
        lastMessage: message.content,
        lastMessageTime: message.timestamp,
        unreadCount: chats[chatIndex].unreadCount + (message.senderId != 'current_user' ? 1 : 0),
      );
      await saveChats(chats);
    }
  }

  Future<void> markMessagesAsRead(String chatId) async {
    final messages = await loadMessages(chatId);
    final updatedMessages = messages.map((msg) {
      if (msg.senderId != 'current_user' && !msg.isRead) {
        return msg.copyWith(isRead: true);
      }
      return msg;
    }).toList();

    await saveMessages(chatId, updatedMessages);

    // Update chat's unread count
    final chats = await loadChats();
    final chatIndex = chats.indexWhere((chat) => chat.id == chatId);
    if (chatIndex != -1) {
      final unreadCount = updatedMessages.where((msg) => msg.senderId != 'current_user' && !msg.isRead).length;
      chats[chatIndex] = chats[chatIndex].copyWith(unreadCount: unreadCount);
      await saveChats(chats);
    }
  }

  Future<void> createChat(ChatModel chat) async {
    final chats = await loadChats();
    chats.insert(0, chat); // Add to beginning
    await saveChats(chats);
  }

  Future<void> deleteChat(String chatId) async {
    final chats = await loadChats();
    chats.removeWhere((chat) => chat.id == chatId);
    await saveChats(chats);

    // Delete messages for this chat
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('${_messagesKey}_$chatId');
  }

  Future<void> toggleMessageLike(String chatId, String messageId, String userId) async {
    try {
      // First try Firebase
      await FirebaseMessageService().toggleMessageLike(chatId, messageId, userId);
    } catch (e) {
      print('Firebase toggle failed, falling back to local: $e');
      // Fallback to local storage
      final messages = await loadMessages(chatId);
      final messageIndex = messages.indexWhere((msg) => msg.id == messageId);
      if (messageIndex != -1) {
        final message = messages[messageIndex];
        final likes = List<String>.from(message.likes);
        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }
        messages[messageIndex] = message.copyWith(likes: likes);
        await saveMessages(chatId, messages);
      }
    }
  }

  Future<void> addReactionToMessage(String chatId, String messageId, ReactionModel reaction) async {
    final messages = await loadMessages(chatId);
    final messageIndex = messages.indexWhere((msg) => msg.id == messageId);
    if (messageIndex != -1) {
      final message = messages[messageIndex];
      final reactions = List<ReactionModel>.from(message.reactions);
      reactions.add(reaction);
      messages[messageIndex] = message.copyWith(reactions: reactions);
      await saveMessages(chatId, messages);
    }
  }

  Future<void> removeReactionFromMessage(String chatId, String messageId, String userId, String emoji) async {
    final messages = await loadMessages(chatId);
    final messageIndex = messages.indexWhere((msg) => msg.id == messageId);
    if (messageIndex != -1) {
      final message = messages[messageIndex];
      final reactions = message.reactions.where((r) => !(r.userId == userId && r.emoji == emoji)).toList();
      messages[messageIndex] = message.copyWith(reactions: reactions);
      await saveMessages(chatId, messages);
    }
  }

  Future<void> addReplyToMessage(String chatId, String messageId, MessageModel reply) async {
    final messages = await loadMessages(chatId);
    final messageIndex = messages.indexWhere((msg) => msg.id == messageId);
    if (messageIndex != -1) {
      final message = messages[messageIndex];
      final replies = List<MessageModel>.from(message.replies);
      replies.add(reply);
      messages[messageIndex] = message.copyWith(replies: replies);
      await saveMessages(chatId, messages);
    }
  }

  Future<void> deleteMessage(String chatId, String messageId) async {
    final messages = await loadMessages(chatId);
    messages.removeWhere((msg) => msg.id == messageId);
    await saveMessages(chatId, messages);

    // Update chat's last message if deleted message was the last one
    final chats = await loadChats();
    final chatIndex = chats.indexWhere((chat) => chat.id == chatId);
    if (chatIndex != -1 && messages.isNotEmpty) {
      final lastMessage = messages.last;
      chats[chatIndex] = chats[chatIndex].copyWith(
        lastMessage: lastMessage.content,
        lastMessageTime: lastMessage.timestamp,
      );
      await saveChats(chats);
    }
  }
}
