import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import 'cloud_sync_service.dart';

/// تخزين محلي بسيط. يمكن استبداله لاحقاً بـ Firebase أو Supabase
/// دون تغيير الشاشات، لأن الشاشات تتعامل مع AppState فقط.
class StorageService {
  static const String _profileKey = 'member_profile';
  static const String _favoritesKey = 'favorite_landmarks';
  static const String _remoteConfigKey = 'remote_app_config';
  static const String _remoteMediaKey = 'remote_media';

  Future<MemberProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return MemberProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(MemberProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<void> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
  }

  Future<List<String>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoritesKey) ?? <String>[];
  }

  Future<RemoteAppConfig?> loadRemoteConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_remoteConfigKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return RemoteAppConfig.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveRemoteConfig(RemoteAppConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_remoteConfigKey, jsonEncode(config.toJson()));
  }

  Future<List<RemoteMedia>> loadRemoteMedia() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_remoteMediaKey);
    if (raw == null || raw.isEmpty) return <RemoteMedia>[];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => RemoteMedia.fromFirebase(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <RemoteMedia>[];
    }
  }

  Future<void> saveRemoteMedia(List<RemoteMedia> media) async {
    final prefs = await SharedPreferences.getInstance();
    final list = media
        .map((m) => <String, dynamic>{
              'id': m.id,
              'url': m.url,
              'title': m.title,
              'kind': m.kind,
              'sort': m.sort,
            })
        .toList();
    await prefs.setString(_remoteMediaKey, jsonEncode(list));
  }

  Future<void> saveFavorites(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, ids);
  }
}
