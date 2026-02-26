import '../models/notification_model.dart';

class MockNotificationService {
  static final MockNotificationService _instance = MockNotificationService._internal();
  factory MockNotificationService() => _instance;
  MockNotificationService._internal();

  final List<NotificationModel> _notifications = [];

  Future<List<NotificationModel>> getNotifications() async {
    if (_notifications.isEmpty) {
      _initializeMockNotifications();
    }
    return _notifications;
  }

  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }

  Future<void> markAllAsRead() async {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    _notifications.removeWhere((n) => n.id == notificationId);
  }

  int getUnreadCount() {
    return _notifications.where((n) => !n.isRead).length;
  }

  void _initializeMockNotifications() {
    final now = DateTime.now();
    _notifications.addAll([
      NotificationModel(
        id: '1',
        type: 'like',
        title: 'New Like',
        message: 'Sarah Johnson liked your Flutter post',
        senderId: 'user2',
        senderUsername: 'Sarah Johnson',
        senderAvatarUrl: 'https://i.pravatar.cc/150?img=2',
        postId: 'post1',
        skillTag: 'Flutter',
        timestamp: now.subtract(const Duration(minutes: 5)),
        isRead: false,
      ),
      NotificationModel(
        id: '2',
        type: 'comment',
        title: 'New Comment',
        message: 'Alex Rodriguez commented on your Python tutorial',
        senderId: 'user3',
        senderUsername: 'Alex Rodriguez',
        senderAvatarUrl: 'https://i.pravatar.cc/150?img=3',
        postId: 'post2',
        skillTag: 'Python',
        timestamp: now.subtract(const Duration(hours: 1)),
        isRead: false,
      ),
      NotificationModel(
        id: '3',
        type: 'follow',
        title: 'New Follower',
        message: 'Michael Chen started following you',
        senderId: 'user1',
        senderUsername: 'Michael Chen',
        senderAvatarUrl: 'https://i.pravatar.cc/150?img=1',
        timestamp: now.subtract(const Duration(hours: 2)),
        isRead: true,
      ),
      NotificationModel(
        id: '4',
        type: 'skill_match',
        title: 'Skill Match',
        message: 'New React Native content matches your skills',
        senderId: 'system',
        senderUsername: 'SkillNet',
        skillTag: 'React Native',
        timestamp: now.subtract(const Duration(hours: 3)),
        isRead: false,
      ),
      NotificationModel(
        id: '5',
        type: 'message',
        title: 'New Message',
        message: 'Emma Wilson sent you a message',
        senderId: 'user4',
        senderUsername: 'Emma Wilson',
        senderAvatarUrl: 'https://i.pravatar.cc/150?img=4',
        timestamp: now.subtract(const Duration(hours: 4)),
        isRead: true,
      ),
      NotificationModel(
        id: '6',
        type: 'like',
        title: 'New Like',
        message: 'David Kim liked your Data Science post',
        senderId: 'user5',
        senderUsername: 'David Kim',
        senderAvatarUrl: 'https://i.pravatar.cc/150?img=5',
        postId: 'post3',
        skillTag: 'Data Science',
        timestamp: now.subtract(const Duration(hours: 6)),
        isRead: false,
      ),
    ]);
  }

  // Add a new notification (for testing/demo purposes)
  Future<void> addNotification(NotificationModel notification) async {
    _notifications.insert(0, notification);
  }
}
