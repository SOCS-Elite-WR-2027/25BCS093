import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';

class StorageService {
  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<Map<String, dynamic>?> loadState() async {
    final prefs = await _prefs;
    final raw = prefs.getString(AppConstants.storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return Map<String, dynamic>.from(decoded as Map);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveState(Map<String, dynamic> state) async {
    final prefs = await _prefs;
    await prefs.setString(AppConstants.storageKey, jsonEncode(state));
  }

  Future<void> clear() async {
    final prefs = await _prefs;
    await prefs.remove(AppConstants.storageKey);
  }
}
