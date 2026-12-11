import 'package:flutter/foundation.dart';

import '../../data/clan_data.dart';
import '../models/models.dart';
import 'cloud_sync_service.dart';
import 'storage_service.dart';

class AppState extends ChangeNotifier {
  AppState(this._storage, {CloudSyncService? cloud})
      : _cloud = cloud ?? CloudSyncService();

  final StorageService _storage;
  final CloudSyncService _cloud;
  RemoteAppConfig? _remoteConfig;
  List<RemoteMedia> _remoteMedia = <RemoteMedia>[];

  /// العنوان الرئيسي الحي من السحابة، أو الافتراضي المحلي.
  String get appTitle => _remoteConfig?.title ?? ClanData.appName;
  String get appSubtitle => _remoteConfig?.subtitle ?? ClanData.appTagline;
  String get heroTitle => _remoteConfig?.heroTitle ?? ClanData.heroTitle;
  String get heroSubtitle =>
      _remoteConfig?.heroSubtitle ?? ClanData.heroSubtitle;
  String get announcement =>
      _remoteConfig?.announcement ?? ClanData.programs.first.title;
  String get councilNotice => _remoteConfig?.councilNotice ?? '';
  String? get iconUrl => _remoteConfig?.iconUrl;
  String? get splashUrl => _remoteConfig?.splashUrl;
  List<RemoteMedia> get remoteMedia => List<RemoteMedia>.unmodifiable(_remoteMedia);
  RemoteAppConfig? get remoteConfig => _remoteConfig;
  CloudSyncService get cloud => _cloud;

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
    // آخر نسخة سحابية محفوظة على الجهاز (تعمل دون اتصال أيضاً)
    _remoteConfig = await _storage.loadRemoteConfig();
    _remoteMedia = await _storage.loadRemoteMedia();
    _ready = true;
    notifyListeners();
    // تحديث حي من السحابة في الخلفية إن كانت مفعّلة
    _refreshCloud();
  }

  Future<void> _refreshCloud() async {
    if (!cloudEnabled) return;
    await _cloud.init();
    if (_profile != null) {
      await _cloud.touchPresence(_profile!.phone);
    }
    final cfg = await _cloud.fetchConfig();
    if (cfg != null) {
      _remoteConfig = cfg;
      await _storage.saveRemoteConfig(cfg);
    }
    final media = await _cloud.fetchMedia();
    if (media.isNotEmpty) {
      _remoteMedia = media;
      await _storage.saveRemoteMedia(media);
    }
    notifyListeners();
    // بثّ حي: تعديلات اللوحة تصل التطبيق فوراً
    _cloud.watchConfig().listen((cfg) async {
      if (cfg != null) {
        _remoteConfig = cfg;
        await _storage.saveRemoteConfig(cfg);
        notifyListeners();
      }
    });
  }

  Future<void> saveProfile(MemberProfile profile) async {
    _profile = profile;
    await _storage.saveProfile(profile);
    notifyListeners();
    // يصل المديرَ في لوحة التحكم كتسجيل جديد حي
    if (cloudEnabled) {
      await _cloud.registerMember(
        id: profile.phone,
        name: profile.name,
        branch: profile.branch,
        phone: profile.phone,
        role: profile.role.label,
      );
    }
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
