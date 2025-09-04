import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';
  static const String _isLoggedInKey = 'is_logged_in';

  // Generate a simple hash for password (in production, use proper hashing)
  static String _hashPassword(String password) {
    // Simple hash for demo - in production use bcrypt or similar
    return base64.encode(utf8.encode(password));
  }

  // Generate unique ID
  static String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        Random().nextInt(9999).toString();
  }

  // Register a new user
  static Future<bool> registerUser({
    required String username,
    required String email,
    required String password,
    required String name,
    String? phone,
    String? employeeId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Check if username or email already exists
      final existingUsers = await _getAllUsers();
      if (existingUsers.any((user) =>
          user.username.toLowerCase() == username.toLowerCase() ||
          user.email.toLowerCase() == email.toLowerCase())) {
        return false; // User already exists
      }

      // Create new user
      final newUser = User(
        id: _generateId(),
        username: username,
        email: email,
        passwordHash: _hashPassword(password),
        name: name,
        phone: phone,
        employeeId: employeeId,
        createdAt: DateTime.now(),
        isActive: true,
      );

      // Add to users list
      existingUsers.add(newUser);
      await _saveAllUsers(existingUsers);

      return true;
    } catch (e) {
      print('Error registering user: $e');
      return false;
    }
  }

  // Login user
  static Future<User?> loginUser({
    required String usernameOrEmail,
    required String password,
  }) async {
    try {
      final users = await _getAllUsers();
      final user = users.firstWhere(
        (user) =>
            (user.username.toLowerCase() == usernameOrEmail.toLowerCase() ||
                user.email.toLowerCase() == usernameOrEmail.toLowerCase()) &&
            user.passwordHash == _hashPassword(password),
        orElse: () => throw Exception('User not found'),
      );

      if (user.isActive) {
        // Save current user session
        await _saveCurrentUser(user);
        await _setLoginStatus(true);
        return user;
      }

      return null;
    } catch (e) {
      print('Error logging in: $e');
      return null;
    }
  }

  // Logout user
  static Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currentUserKey);
      await prefs.setBool(_isLoggedInKey, false);
    } catch (e) {
      print('Error logging out: $e');
    }
  }

  // Get current logged in user
  static Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_currentUserKey);
      if (userJson != null) {
        return User.fromJson(jsonDecode(userJson));
      }
      return null;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_isLoggedInKey) ?? false;
    } catch (e) {
      print('Error checking login status: $e');
      return false;
    }
  }

  // Update user profile
  static Future<bool> updateUserProfile({
    required String userId,
    String? name,
    String? phone,
    String? employeeId,
  }) async {
    try {
      final users = await _getAllUsers();
      final userIndex = users.indexWhere((user) => user.id == userId);

      if (userIndex != -1) {
        final updatedUser = users[userIndex].copyWith(
          name: name,
          phone: phone,
          employeeId: employeeId,
        );

        users[userIndex] = updatedUser;
        await _saveAllUsers(users);

        // Update current user if it's the same user
        final currentUser = await getCurrentUser();
        if (currentUser?.id == userId) {
          await _saveCurrentUser(updatedUser);
        }

        return true;
      }

      return false;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  // Change password
  static Future<bool> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final users = await _getAllUsers();
      final userIndex = users.indexWhere((user) => user.id == userId);

      if (userIndex != -1) {
        final user = users[userIndex];

        // Verify current password
        if (user.passwordHash != _hashPassword(currentPassword)) {
          return false;
        }

        // Update password
        final updatedUser = user.copyWith(
          passwordHash: _hashPassword(newPassword),
        );

        users[userIndex] = updatedUser;
        await _saveAllUsers(users);

        // Update current user if it's the same user
        final currentUser = await getCurrentUser();
        if (currentUser?.id == userId) {
          await _saveCurrentUser(updatedUser);
        }

        return true;
      }

      return false;
    } catch (e) {
      print('Error changing password: $e');
      return false;
    }
  }

  // Delete user account
  static Future<bool> deleteUserAccount(String userId) async {
    try {
      final users = await _getAllUsers();
      users.removeWhere((user) => user.id == userId);
      await _saveAllUsers(users);

      // Logout if it's the current user
      final currentUser = await getCurrentUser();
      if (currentUser?.id == userId) {
        await logout();
      }

      return true;
    } catch (e) {
      print('Error deleting user account: $e');
      return false;
    }
  }

  // Helper methods
  static Future<List<User>> _getAllUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString(_usersKey);
      if (usersJson != null) {
        final List<dynamic> jsonList = jsonDecode(usersJson);
        return jsonList.map((json) => User.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error getting all users: $e');
      return [];
    }
  }

  static Future<void> _saveAllUsers(List<User> users) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = users.map((user) => user.toJson()).toList();
      await prefs.setString(_usersKey, jsonEncode(jsonList));
    } catch (e) {
      print('Error saving all users: $e');
    }
  }

  static Future<void> _saveCurrentUser(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
    } catch (e) {
      print('Error saving current user: $e');
    }
  }

  static Future<void> _setLoginStatus(bool isLoggedIn) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, isLoggedIn);
    } catch (e) {
      print('Error setting login status: $e');
    }
  }
}

