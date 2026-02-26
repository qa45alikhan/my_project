//notification_settings_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/local_notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final LocalNotificationService _notificationService = LocalNotificationService();

  // Notification preferences
  bool _likesEnabled = true;
  bool _commentsEnabled = true;
  bool _followsEnabled = true;
  bool _mentionsEnabled = true;
  bool _messagesEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _scheduledReminders = false;
  String _reminderFrequency = 'Daily';

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
    _initializeNotificationService();
  }

  Future<void> _initializeNotificationService() async {
    await _notificationService.initialize();
  }

  Future<void> _loadNotificationSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _likesEnabled = prefs.getBool('likesEnabled') ?? true;
        _commentsEnabled = prefs.getBool('commentsEnabled') ?? true;
        _followsEnabled = prefs.getBool('followsEnabled') ?? true;
        _mentionsEnabled = prefs.getBool('mentionsEnabled') ?? true;
        _messagesEnabled = prefs.getBool('messagesEnabled') ?? true;
        _soundEnabled = prefs.getBool('soundEnabled') ?? true;
        _vibrationEnabled = prefs.getBool('vibrationEnabled') ?? true;
        _scheduledReminders = prefs.getBool('scheduledReminders') ?? false;
        _reminderFrequency = prefs.getString('reminderFrequency') ?? 'Daily';
      });
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _updateSetting(String key, dynamic value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is String) {
        await prefs.setString(key, value);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating setting: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader('Push Notifications'),
          _buildSwitchTile(
            icon: Icons.favorite,
            title: 'Likes',
            subtitle: 'Get notified when someone likes your posts',
            value: _likesEnabled,
            onChanged: (value) {
              setState(() => _likesEnabled = value);
              _updateSetting('likesEnabled', value);
            },
          ),
          _buildSwitchTile(
            icon: Icons.comment,
            title: 'Comments',
            subtitle: 'Get notified when someone comments on your posts',
            value: _commentsEnabled,
            onChanged: (value) {
              setState(() => _commentsEnabled = value);
              _updateSetting('commentsEnabled', value);
            },
          ),
          _buildSwitchTile(
            icon: Icons.person_add,
            title: 'Follows',
            subtitle: 'Get notified when someone follows you',
            value: _followsEnabled,
            onChanged: (value) {
              setState(() => _followsEnabled = value);
              _updateSetting('followsEnabled', value);
            },
          ),
          _buildSwitchTile(
            icon: Icons.alternate_email,
            title: 'Mentions',
            subtitle: 'Get notified when someone mentions you',
            value: _mentionsEnabled,
            onChanged: (value) {
              setState(() => _mentionsEnabled = value);
              _updateSetting('mentionsEnabled', value);
            },
          ),
          _buildSwitchTile(
            icon: Icons.message,
            title: 'Messages',
            subtitle: 'Get notified for new messages',
            value: _messagesEnabled,
            onChanged: (value) {
              setState(() => _messagesEnabled = value);
              _updateSetting('messagesEnabled', value);
            },
          ),

          const SizedBox(height: 24),
          _buildSectionHeader('Notification Style'),
          _buildSwitchTile(
            icon: Icons.volume_up,
            title: 'Sound',
            subtitle: 'Play notification sounds',
            value: _soundEnabled,
            onChanged: (value) {
              setState(() => _soundEnabled = value);
              _updateSetting('soundEnabled', value);
            },
          ),
          _buildSwitchTile(
            icon: Icons.vibration,
            title: 'Vibration',
            subtitle: 'Vibrate for notifications',
            value: _vibrationEnabled,
            onChanged: (value) {
              setState(() => _vibrationEnabled = value);
              _updateSetting('vibrationEnabled', value);
            },
          ),

          const SizedBox(height: 24),
          _buildSectionHeader('Reminders'),
          _buildSwitchTile(
            icon: Icons.schedule,
            title: 'Scheduled Reminders',
            subtitle: 'Get reminded to check the app',
            value: _scheduledReminders,
            onChanged: (value) {
              setState(() => _scheduledReminders = value);
              _updateSetting('scheduledReminders', value);
              if (value) {
                _scheduleReminder();
              } else {
                _cancelReminder();
              }
            },
          ),
          if (_scheduledReminders) _buildReminderFrequencySelector(),

          const SizedBox(height: 24),
          _buildSectionHeader('Quick Actions'),
          _buildActionTile(
            icon: Icons.notifications_off,
            title: 'Pause All Notifications',
            subtitle: 'Temporarily disable all notifications for 1 hour',
            onTap: _pauseAllNotifications,
          ),
          _buildActionTile(
            icon: Icons.notifications_active,
            title: 'Test Notification',
            subtitle: 'Send a test notification',
            onTap: _sendTestNotification,
          ),
          _buildActionTile(
            icon: Icons.clear_all,
            title: 'Clear All Notifications',
            subtitle: 'Remove all notifications from history',
            onTap: _clearAllNotifications,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildReminderFrequencySelector() {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.repeat,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: const Text(
          'Reminder Frequency',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('Current: $_reminderFrequency'),
        children: ['Daily', 'Weekly', 'Monthly'].map((frequency) {
          return RadioListTile<String>(
            title: Text(frequency),
            value: frequency,
            groupValue: _reminderFrequency,
            onChanged: (value) {
              if (value != null) {
                setState(() => _reminderFrequency = value);
                _updateSetting('reminderFrequency', value);
                _scheduleReminder();
              }
            },
            activeColor: Theme.of(context).colorScheme.primary,
          );
        }).toList(),
      ),
    );
  }

  Future<void> _scheduleReminder() async {
    if (!_scheduledReminders) return;

    try {
      // Schedule reminder based on frequency
      final now = DateTime.now();
      DateTime scheduledTime;

      switch (_reminderFrequency) {
        case 'Daily':
          scheduledTime = DateTime(now.year, now.month, now.day + 1, 9, 0); // Tomorrow 9 AM
          break;
        case 'Weekly':
          scheduledTime = DateTime(now.year, now.month, now.day + 7, 9, 0); // Next week 9 AM
          break;
        case 'Monthly':
          final nextMonth = (now.month == 12) ? DateTime(now.year + 1, 1, now.day, 9, 0) 
              : DateTime(now.year, now.month + 1, now.day, 9, 0); // Next month 9 AM
          scheduledTime = nextMonth;
          break;
        default:
          return;
      }

      await _notificationService.scheduleNotification(
        id: 999,
        title: 'SkillNet Reminder',
        body: 'Don\'t forget to check out new skills and connect with the community!',
        scheduledTime: scheduledTime,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reminder scheduled for ${_formatDate(scheduledTime)}'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error scheduling reminder: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _cancelReminder() async {
    try {
      await _notificationService.cancelNotification(999);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reminder cancelled'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error cancelling reminder: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _pauseAllNotifications() async {
    try {
      await _notificationService.pauseNotifications();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All notifications paused for 1 hour'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error pausing notifications: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _sendTestNotification() async {
    try {
      await _notificationService.showNotification(
        title: 'Test Notification',
        body: 'This is a test notification from SkillNet!',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test notification sent'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending test notification: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _clearAllNotifications() async {
    try {
      await _notificationService.clearAllNotifications();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All notifications cleared'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error clearing notifications: $e'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}