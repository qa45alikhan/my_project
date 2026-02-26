import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import 'firebase_messaging_service.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream of UserModel for auth state changes
  Stream<UserModel?> get authStateChanges {
    return _auth.authStateChanges().map((firebaseUser) {
      print('authStateChanges: firebaseUser = ${firebaseUser?.email}');
      if (firebaseUser == null) return null;

      // Return basic user model from Firebase Auth (no async Firestore fetch to avoid loading)
      return UserModel(
        id: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        username: firebaseUser.displayName ?? firebaseUser.email?.split('@')[0] ?? 'user',
        skills: [],
        createdAt: DateTime.now(),
        isProfileComplete: false,
      );
    });
  }

  // Sign up with email and password
  Future<UserModel?> signUp(String email, String password, String username) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create user document in Firestore first
      final userModel = UserModel(
        id: userCredential.user!.uid,
        email: email,
        username: username,
        skills: [],
        createdAt: DateTime.now(),
        isProfileComplete: false,
      );

      await _firestore.collection('users').doc(userModel.id).set(userModel.toJson());

      // Update display name (optional, as we store in Firestore)
      try {
        await userCredential.user?.updateDisplayName(username);
      } catch (e) {
        print('Failed to update display name: $e');
      }

      return userModel;
    } catch (e) {
      throw e;
    }
  }

  // Sign in with email and password
  Future<UserModel?> signIn(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save FCM token to Firestore after successful login
      try {
        final messagingService = FirebaseMessagingService();
        await messagingService.saveTokenToFirestore(userCredential.user!.uid);
      } catch (e) {
        print('Failed to save FCM token: $e');
      }

      // Fetch user data from Firestore (consistent with authStateChanges)
      try {
        final userDoc = await _firestore.collection('users').doc(userCredential.user!.uid).get();
        if (userDoc.exists && userDoc.data() != null) {
          final data = userDoc.data()!;
          data['id'] = userCredential.user!.uid;
          return UserModel.fromJson(data);
        }
      } catch (e) {
        print('Error fetching user data from Firestore: $e');
      }

      // Fallback to basic user model if Firestore fetch fails
      return UserModel(
        id: userCredential.user!.uid,
        email: email,
        username: userCredential.user!.displayName ?? email.split('@')[0],
        skills: [],
        createdAt: DateTime.now(),
        isProfileComplete: false,
      );
    } catch (e) {
      throw e;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get current user
  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;

    try {
      // Fetch user data from Firestore
      final userDoc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      if (userDoc.exists && userDoc.data() != null) {
        final data = userDoc.data()!;
        data['id'] = firebaseUser.uid;
        return UserModel.fromJson(data);
      }
    } catch (e) {
      print('Error fetching current user: $e');
    }

    // Fallback to basic user model
    return UserModel(
      id: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      username: firebaseUser.displayName ?? firebaseUser.email?.split('@')[0] ?? 'user',
      skills: [],
      createdAt: DateTime.now(),
      isProfileComplete: false,
    );
  }

  UserModel? get currentUser {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;

    return UserModel(
      id: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      username: firebaseUser.displayName ?? firebaseUser.email?.split('@')[0] ?? 'user',
      skills: [], // This would need to be fetched from Firestore
      createdAt: DateTime.now(), // This would need to be fetched from Firestore
      isProfileComplete: false, // This would need to be fetched from Firestore
    );
  }

  // Update user profile
  Future<void> updateProfile(UserModel user) async {
    await _firestore.collection('users').doc(user.id).update(user.toJson());
  }

  // Clear user data (for error handling)
  Future<void> clearUserData() async {
    await signOut();
  }
}
