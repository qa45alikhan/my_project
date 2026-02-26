//auth_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _userKey = 'current_user';
  static const String _isLoggedInKey = 'is_logged_in';

  // Mock login - just validate email format and save user data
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

    // Create mock user data
    final user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: email.split('@')[0],
      email: email,
      bio: 'Welcome to SkillNet! Share your skills and learn from others.',
      profileImageUrl: null,
      skills: ['Beginner'],
      isProfileComplete: true,
      createdAt: DateTime.now(),
    );

    await _saveUserData(user);
    await _setLoggedIn(true);

    return "Success";
  }

  // Mock signup
  Future<String?> signUp(String email, String password) async {
    // Same validation as login
    return await login(email, password);
  }

  // Mock Google login
  Future<void> signInWithGoogle() async {
    // Create mock Google user
    final user = UserModel(
      id: 'google_${DateTime.now().millisecondsSinceEpoch}',
      username: 'GoogleUser',
      email: 'google@example.com',
      bio: 'Signed in with Google',
      profileImageUrl: 'https://via.placeholder.com/150',
      skills: ['Developer', 'Flutter'],
      isProfileComplete: true,
      createdAt: DateTime.now(),
    );

    await _saveUserData(user);
    await _setLoggedIn(true);
  }

  // Mock password reset
  Future<void> resetPassword(String email) async {
    // Just return success for demo
    return;
  }

  // Logout
  Future<void> logout() async {
    await _setLoggedIn(false);
    await clearUserData();
  }

  // Save user data to SharedPreferences
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    userData.forEach((key, value) {
      if (value is String) {
        prefs.setString(key, value);
      } else if (value is int) {
        prefs.setInt(key, value);
      } else if (value is double) {
        prefs.setDouble(key, value);
      } else if (value is bool) {
        prefs.setBool(key, value);
      } else if (value is List<String>) {
        prefs.setStringList(key, value);
      }
    });
  }

  // Get user data from SharedPreferences
  Future<Map<String, dynamic>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'username': prefs.getString('username') ?? '',
      'bio': prefs.getString('bio') ?? 'No bio yet',
      'followers': prefs.getInt('followers') ?? 0,
      'following': prefs.getInt('following') ?? 0,
      'skillTag': prefs.getString('skillTag') ?? '',
      'profileImageUrl': prefs.getString('profileImageUrl') ?? '',
    };
  }

  // Update specific user data
  Future<void> updateUserData(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) {
      prefs.setString(key, value);
    } else if (value is int) {
      prefs.setInt(key, value);
    } else if (value is double) {
      prefs.setDouble(key, value);
    } else if (value is bool) {
      prefs.setBool(key, value);
    } else if (value is List<String>) {
      prefs.setStringList(key, value);
    }
  }

  // Update entire UserModel
  Future<void> updateUserModel(UserModel updatedUser) async {
    await _saveUserData(updatedUser);
    // Also update individual prefs for backward compatibility
    await saveUserData({
      'username': updatedUser.username,
      'bio': updatedUser.bio ?? '',
      'skills': updatedUser.skills,
      'skillTag': updatedUser.skills.isNotEmpty ? updatedUser.skills.first : '',
      'profileImageUrl': updatedUser.profileImageUrl ?? '',
    });
  }

  // Clear user data (for logout)
  Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  // Helper methods for user data management
  Future<void> _saveUserData(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<UserModel?> _getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      return UserModel.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  Future<UserModel?> getCurrentUser() async {
    return await _getCurrentUser();
  }

  Future<void> _setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, value);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  // Mock auth state changes stream - returns UserModel instead of Firebase User
  Stream<UserModel?> get authStateChanges {
    // For mock purposes, check if user data exists in SharedPreferences
    return Stream.fromFuture(_getCurrentUser());
  }
}
