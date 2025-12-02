import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create user profile after registration
  Future<void> createUserProfile({
    required String userId,
    required String username,
    required String email,
    String? displayName,
  }) async {
    try {
      final lowercaseUsername = username.toLowerCase();

      // Create user profile document
      await _firestore.collection('users').doc(userId).set({
        'username': lowercaseUsername,
        'email': email,
        'displayName': displayName ?? username,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Create username lookup document for uniqueness and quick lookup
      await _firestore.collection('usernames').doc(lowercaseUsername).set({
        'userId': userId,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to create user profile: ${e.toString()}');
    }
  }

  // Check if username is available
  Future<bool> isUsernameAvailable(String username) async {
    try {
      final lowercaseUsername = username.toLowerCase();
      final doc = await _firestore
          .collection('usernames')
          .doc(lowercaseUsername)
          .get();
      return !doc.exists;
    } catch (e) {
      throw Exception('Failed to check username availability: ${e.toString()}');
    }
  }

  // Get user email by username
  Future<String?> getEmailByUsername(String username) async {
    try {
      final lowercaseUsername = username.toLowerCase();
      final doc = await _firestore
          .collection('usernames')
          .doc(lowercaseUsername)
          .get();

      if (doc.exists) {
        return doc.data()?['email'] as String?;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get email by username: ${e.toString()}');
    }
  }

  // Get user profile by userId
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();

      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user profile: ${e.toString()}');
    }
  }

  // Update user profile
  Future<void> updateUserProfile(
    String userId,
    Map<String, dynamic> data,
  ) async {
    try {
      final Map<String, dynamic> updateData = Map<String, dynamic>.from(data);
      updateData['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection('users').doc(userId).update(updateData);
    } catch (e) {
      throw Exception('Failed to update user profile: ${e.toString()}');
    }
  }

  // Delete user profile (cleanup when account is deleted)
  Future<void> deleteUserProfile(String userId, String username) async {
    try {
      final lowercaseUsername = username.toLowerCase();

      // Delete user profile
      await _firestore.collection('users').doc(userId).delete();

      // Delete username lookup
      await _firestore.collection('usernames').doc(lowercaseUsername).delete();
    } catch (e) {
      throw Exception('Failed to delete user profile: ${e.toString()}');
    }
  }

  // Update username
  Future<void> updateUsername(
    String userId,
    String oldUsername,
    String newUsername,
  ) async {
    try {
      final oldLowercase = oldUsername.toLowerCase();
      final newLowercase = newUsername.toLowerCase();

      await _firestore.runTransaction((transaction) async {
        // Check if new username is available
        final newUsernameDoc = _firestore
            .collection('usernames')
            .doc(newLowercase);
        final snapshot = await transaction.get(newUsernameDoc);

        if (snapshot.exists) {
          throw Exception('Username is already taken');
        }

        // Get old username doc to preserve email
        final oldUsernameDoc = _firestore
            .collection('usernames')
            .doc(oldLowercase);
        final oldSnapshot = await transaction.get(oldUsernameDoc);
        final email = oldSnapshot.exists
            ? (oldSnapshot.data()?['email'] as String?)
            : null;

        // Delete old username lookup
        transaction.delete(oldUsernameDoc);

        // Create new username lookup
        transaction.set(newUsernameDoc, {
          'userId': userId,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Update user profile
        final userDoc = _firestore.collection('users').doc(userId);
        transaction.update(userDoc, {
          'username': newLowercase,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      throw Exception('Failed to update username: ${e.toString()}');
    }
  }

  // Validate username format
  static bool isValidUsername(String username) {
    // Username must be 3-20 characters, alphanumeric + underscore only
    final usernameRegex = RegExp(r'^[a-zA-Z0-9_]{3,20}$');
    return usernameRegex.hasMatch(username);
  }

  // Get username validation error message
  static String? validateUsername(String username) {
    if (username.isEmpty) {
      return 'Username is required';
    }
    if (username.length < 3) {
      return 'Username must be at least 3 characters';
    }
    if (username.length > 20) {
      return 'Username must be less than 20 characters';
    }
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
      return 'Username can only contain letters, numbers, and underscores';
    }
    return null; // Valid
  }
}
