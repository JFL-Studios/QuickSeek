import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/session.dart';

class SessionStore {
  const SessionStore(this._prefs);

  static const _key = 'qs_active_session';

  final SharedPreferences _prefs;

  ActiveSession? load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = (jsonDecode(raw) as Map).cast<String, dynamic>();
      final session = ActiveSession.fromJson(map);
      if (session.code.isEmpty || session.token.isEmpty) return null;
      return session;
    } catch (_) {
      return null;
    }
  }

  Future<void> save(ActiveSession session) => _prefs.setString(_key, jsonEncode(session.toJson()));

  Future<void> clear() => _prefs.remove(_key);
}
