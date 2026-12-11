import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract interface class ReadFlagsStorage {
  Future<Map<String, bool>?> loadReadFlags();

  Future<void> saveReadFlags(Map<String, bool> flags);
}

class SharedPreferencesReadFlagsStorage implements ReadFlagsStorage {
  SharedPreferencesReadFlagsStorage({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'notice_read_flags';

  final SharedPreferencesAsync _preferences;

  @override
  Future<Map<String, bool>?> loadReadFlags() async {
    final value = await _preferences.getString(_key);
    if (value == null) {
      return null;
    }

    final decoded = jsonDecode(value);
    if (decoded is! Map<String, dynamic> ||
        decoded.values.any((flag) => flag is! bool)) {
      throw const FormatException('Stored notice read flags are invalid.');
    }
    return decoded.map((id, isRead) => MapEntry(id, isRead as bool));
  }

  @override
  Future<void> saveReadFlags(Map<String, bool> flags) {
    return _preferences.setString(_key, jsonEncode(flags));
  }
}
