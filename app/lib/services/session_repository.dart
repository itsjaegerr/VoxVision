import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/learning.dart';

class SessionRepository {
  static const _storageKey = 'voxvision.sessions.v1';

  Future<List<LearningSession>?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_storageKey);
    if (encoded == null) return null;

    try {
      final decoded = decodeSessions(encoded);
      return decoded;
    } on FormatException {
      await preferences.remove(_storageKey);
      rethrow;
    } on TypeError catch (error) {
      await preferences.remove(_storageKey);
      throw FormatException('Saved session data has invalid fields: $error');
    }
  }

  List<LearningSession> decodeSessions(String encoded) {
    final decoded = jsonDecode(encoded) as List<dynamic>;
    return decoded
        .map((item) => LearningSession.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<LearningSession> sessions) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(_storageKey, encodeSessions(sessions));
    if (!saved) {
      throw Exception('The device did not save the learning sessions.');
    }
  }
}
