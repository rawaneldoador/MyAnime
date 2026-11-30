
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'currentUser';

  static Future<Map<String, dynamic>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersData = prefs.getString(_usersKey);

    if (usersData == null) return {};

    return Map<String, dynamic>.from(jsonDecode(usersData));
  }

  static Future<String> signUp(
    String username,
    String password,
  ) async {
    final users = await _getUsers();

    if (users.containsKey(username)) {
      return "Username already exists";
    }

    users[username] = password;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));

    return "Account created";
  }

  static Future<bool> login(
    String username,
    String password,
  ) async {
    final users = await _getUsers();

    if (users[username] != password) {
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, username);

    return true;
  }

  static Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  static Future<bool> isLoggedIn() async {
    return await getCurrentUser() != null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  // Get favourites belonging to the current user.
  static Future<List<String>> getFavouriteIds() async {
    final username = await getCurrentUser();

    if (username == null) return [];

    final prefs = await SharedPreferences.getInstance();

    return prefs.getStringList('favourites_$username') ?? [];
  }

  // Toggle an anime in the current user's favourites.
  // Returns true if added, false if removed.
  static Future<bool> toggleFavourite(String animeId) async {
    final username = await getCurrentUser();

    if (username == null) return false;

    final prefs = await SharedPreferences.getInstance();
    final key = 'favourites_$username';

    final ids = prefs.getStringList(key) ?? [];

    if (ids.contains(animeId)) {
      ids.remove(animeId);
      await prefs.setStringList(key, ids);
      return false;
    } else {
      ids.add(animeId);
      await prefs.setStringList(key, ids);
      return true;
    }
  }
}
