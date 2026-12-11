import 'package:flutter/foundation.dart';

import '../models/models.dart';
import 'storage_service.dart';

class AppState extends ChangeNotifier {
  AppState(this._storage);

  final StorageService _storage;

  MemberProfile? _profile;
  List<String> _favorites = <String>[];
  bool _ready = false;

  MemberProfile? get profile => _profile;
  bool get isReady => _ready;
  bool get isLoggedIn => _profile != null;
  List<String> get favorites => List<String>.unmodifiable(_favorites);

  Future<void> init() async {
    _profile = await _storage.loadProfile();
    _favorites = await _storage.loadFavorites();
    _ready = true;
    notifyListeners();
  }

  Future<void> saveProfile(MemberProfile profile) async {
    _profile = profile;
    await _storage.saveProfile(profile);
    notifyListeners();
  }

  Future<void> logout() async {
    _profile = null;
    await _storage.clearProfile();
    notifyListeners();
  }

  bool isFavorite(String landmarkId) => _favorites.contains(landmarkId);

  Future<void> toggleFavorite(String landmarkId) async {
    if (_favorites.contains(landmarkId)) {
      _favorites.remove(landmarkId);
    } else {
      _favorites.add(landmarkId);
    }
    await _storage.saveFavorites(_favorites);
    notifyListeners();
  }
}
