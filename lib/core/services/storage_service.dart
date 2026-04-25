import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  late SharedPreferences _prefs;
  
  static const String _tokenKey = 'jwt_token';
  static const String _userIdKey = 'user_id';
  static const String _roleKey = 'user_role';

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // ── Token ──
  Future<bool> setToken(String token) async {
    return await _prefs.setString(_tokenKey, token);
  }

  String? getToken() {
    return _prefs.getString(_tokenKey);
  }

  Future<bool> clearToken() async {
    return await _prefs.remove(_tokenKey);
  }

  bool get hasToken => getToken() != null && getToken()!.isNotEmpty;

  // ── User ID ──
  Future<bool> setUserId(String userId) async {
    return await _prefs.setString(_userIdKey, userId);
  }

  String? getUserId() {
    return _prefs.getString(_userIdKey);
  }

  // ── Role ──
  Future<bool> setRole(String role) async {
    return await _prefs.setString(_roleKey, role);
  }

  String? getRole() {
    return _prefs.getString(_roleKey);
  }

  Future<bool> clearRole() async {
    return await _prefs.remove(_roleKey);
  }

  bool get isPhotographer => getRole() == 'photographer';
  bool get isClient => getRole() == 'user' || getRole() == null;

  // ── Clear All ──
  Future<bool> clearAll() async {
    return await _prefs.clear();
  }
}
