import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

class FirebaseMessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Toggle like on a message
  Future<void> toggleMessageLike(String chatId, String messageId, String userId) async {
    try {
      final messageRef = _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .doc(messageId);

      final messageDoc = await messageRef.get();

      if (messageDoc.exists) {
        final data = messageDoc.data()!;
        final likes = List<String>.from(data['likes'] ?? []);

        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }

        await messageRef.update({'likes': likes});
      } else {
        print('Message $messageId not found in Firebase');
        throw Exception('Message not found in Firebase');
      }
    } catch (e) {
      print('Error toggling message like: $e');
      throw e;
    }
  }

  // Send a message
  Future<void> sendMessage(String senderId, String receiverId, String content) async {
    try {
      final chatId = _getChatId(senderId, receiverId);
      final messageId = DateTime.now().millisecondsSinceEpoch.toString();
      final timestamp = Timestamp.now();

      final messageData = {
        'senderId': senderId,
        'receiverId': receiverId,
        'content': content,
        'timestamp': timestamp,
        'isRead': false,
        'likes': [],
        'reactions': [],
        'replies': [],
      };

      // Use batch write for atomic operations
      final batch = _firestore.batch();

      // Create/update chat document
      final chatRef = _firestore.collection('chats').doc(chatId);
      batch.set(chatRef, {
        'participants': [senderId, receiverId],
        'lastMessage': content,
        'lastMessageTime': timestamp,
        'updatedAt': timestamp,
      }, SetOptions(merge: true));

      // Add message to subcollection
      final messageRef = chatRef.collection('messages').doc(messageId);
      batch.set(messageRef, messageData);

      await batch.commit();
      
      print('Message sent successfully to chat: $chatId');
    } catch (e) {
      print('Error sending message: $e');
      throw e;
    }
  }

  // Get messages for a chat
  Stream<List<MessageModel>> getMessages(String currentUserId, String otherUserId) {
    final chatId = _getChatId(currentUserId, otherUserId);
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return MessageModel.fromJson(data);
          }).toList();
        });
  }

  // Helper method to generate consistent chat ID
  String _getChatId(String userId1, String userId2) {
    final ids = [userId1, userId2]..sort();
    return '${ids[0]}_${ids[1]}';
  }
}
