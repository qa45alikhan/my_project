import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class LocalAuthService {
  static const String _currentUserKey = 'current_user';
  static const String _usersKey = 'auth_users';

  final StreamController<UserModel?> _authStateController = StreamController<UserModel?>.broadcast();

  // Stream for auth state changes
  Stream<UserModel?> get authStateChanges => _authStateController.stream;

  LocalAuthService() {
    _initializeAuthState();
  }

  Future<void> _initializeAuthState() async {
    final currentUser = await getCurrentUser();
    _authStateController.add(currentUser);
  }

  Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_currentUserKey);

    if (userJson != null && userJson.isNotEmpty) {
      try {
        final userData = jsonDecode(userJson);
        return UserModel.fromJson(userData);
      } catch (e) {
        print('Error parsing current user: $e');
      }
    }
    return null;
  }

  Future<String?> login(String email, String password) async {
    // Simple validation
    if (email.isEmpty || password.isEmpty) {
      return "Please fill all fields";
    }

    if (!email.contains('@')) {
      return "Please enter a valid email";
    }

    if (password.length < 6) {
      return "Password must be at least 6 characters";
    }

    // Try to sign in
    final success = await signIn(email, password);
    return success ? "Success" : "Invalid credentials";
  }

  Future<bool> signIn(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);

    if (usersJson != null && usersJson.isNotEmpty) {
      try {
        final List<dynamic> usersData = jsonDecode(usersJson);
        final users = usersData.map((data) => UserModel.fromJson(data)).toList();

        final user = users.where((u) => u.email == email).firstOrNull;
        if (user != null) {
          // In a real app, you'd hash and compare passwords
          // For demo purposes, we'll accept any password for existing users
          final userJson = jsonEncode(user.toJson());
          await prefs.setString(_currentUserKey, userJson);
          _authStateController.add(user);
          return true;
        }
      } catch (e) {
        print('Error parsing users: $e');
      }
    }

    // Create demo user if doesn't exist
    final demoUser = UserModel(
      id: 'current_user',
      username: email.split('@')[0],
      email: email,
      bio: 'Welcome to SkillNet!',
      profileImageUrl: 'https://i.pravatar.cc/150?img=5',
      skills: ['Flutter', 'Dart'],
      following: ['user1', 'user2'],
      createdAt: DateTime.now(),
    );

    await _saveUser(demoUser);
    final userJson = jsonEncode(demoUser.toJson());
    await prefs.setString(_currentUserKey, userJson);
    _authStateController.add(demoUser);
    return true;
  }

  Future<bool> signUp(String email, String password, String username) async {
    final prefs = await SharedPreferences.getInstance();

    // Check if user already exists
    final existingUser = await getUserByEmail(email);
    if (existingUser != null) {
      return false; // User already exists
    }

    // Create new user
    final newUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: username,
      email: email,
      bio: 'Welcome to SkillNet!',
      profileImageUrl: 'https://i.pravatar.cc/150?img=${DateTime.now().millisecond % 10}',
      skills: ['Flutter', 'Dart'],
      following: ['user1', 'user2'], // Default following to show posts in following tab
      createdAt: DateTime.now(),
    );

    await _saveUser(newUser);
    final userJson = jsonEncode(newUser.toJson());
    await prefs.setString(_currentUserKey, userJson);
    _authStateController.add(newUser);
    return true;
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
    _authStateController.add(null);
  }

  Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
    await prefs.remove(_usersKey);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);

    if (usersJson != null && usersJson.isNotEmpty) {
      try {
        final List<dynamic> usersData = jsonDecode(usersJson);
        final users = usersData.map((data) => UserModel.fromJson(data)).toList();
        return users.where((user) => user.email == email).firstOrNull;
      } catch (e) {
        print('Error parsing users: $e');
      }
    }
    return null;
  }

  Future<void> _saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString(_usersKey);
    List<dynamic> usersData = [];

    if (usersJson != null && usersJson.isNotEmpty) {
      try {
        usersData = jsonDecode(usersJson);
      } catch (e) {
        print('Error parsing users: $e');
      }
    }

    // Remove existing user if present
    usersData.removeWhere((u) => u['id'] == user.id);

    // Add updated user
    usersData.add(user.toJson());

    await prefs.setString(_usersKey, jsonEncode(usersData));
  }

  Future<bool> resetPassword(String email) async {
    // In a real app, this would send a reset email
    // For local storage, we'll just return true
    final user = await getUserByEmail(email);
    return user != null;
  }

  Future<void> updateProfile(UserModel user) async {
    await _saveUser(user);

    // Update current user if it's the same user or if no current user is set
    final currentUser = await getCurrentUser();
    if (currentUser == null || currentUser.id == user.id) {
      final prefs = await SharedPreferences.getInstance();
      final userJson = jsonEncode(user.toJson());
      await prefs.setString(_currentUserKey, userJson);
      _authStateController.add(user);
    }
  }

  void dispose() {
    _authStateController.close();
  }
}
