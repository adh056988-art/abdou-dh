import 'dart:async';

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
  Timer? _pullTimer;
  String _syncStatus = 'local'; // local | syncing | synced | error
  String? _lastSyncAt;

  /// حالة المزامنة: local (بلا سحابة) أو syncing أو synced أو error.
  String get syncStatus => _syncStatus;
  String? get lastSyncAt => _lastSyncAt;
  bool get isCloudOn => cloudEnabled;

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
    _syncStatus = 'synced';
    _lastSyncAt = DateTime.now().toIso8601String();
    notifyListeners();
    // بثّ حي: تعديلات اللوحة تصل التطبيق فوراً
    _cloud.watchConfig().listen((cfg) async {
      if (cfg != null) {
        _remoteConfig = cfg;
        _lastSyncAt = DateTime.now().toIso8601String();
        _syncStatus = 'synced';
        await _storage.saveRemoteConfig(cfg);
        notifyListeners();
      }
    });
    _cloud.watchMedia().listen((media) async {
      if (media.isNotEmpty) {
        _remoteMedia = media;
        await _storage.saveRemoteMedia(media);
        notifyListeners();
      }
    });
    // سحب دوري احتياطي: يعمل مع Firebase ومع أي اتصال متقطع
    _pullTimer?.cancel();
    _pullTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      refreshFromCloud();
    });
  }

  /// سحب فوري من السحابة. يُستدعى من زر «تحديث الآن».
  Future<bool> refreshFromCloud() async {
    if (!cloudEnabled) return false;
    _syncStatus = 'syncing';
    notifyListeners();
    final cfg = await _cloud.fetchConfig();
    final media = await _cloud.fetchMedia();
    if (cfg != null) {
      _remoteConfig = cfg;
      await _storage.saveRemoteConfig(cfg);
    }
    if (media.isNotEmpty) {
      _remoteMedia = media;
      await _storage.saveRemoteMedia(media);
    }
    _syncStatus = cfg != null ? 'synced' : 'error';
    if (cfg != null) _lastSyncAt = DateTime.now().toIso8601String();
    notifyListeners();
    return cfg != null;
  }

  /// نشر الإعدادات من داخل التطبيق إلى السحابة.
  /// بعدها يتحدّث التطبيق عند كل الأعضاء تلقائياً.
  Future<bool> publishConfig({
    required String title,
    required String subtitle,
    required String heroTitle,
    required String heroSubtitle,
    required String announcement,
    required String councilNotice,
    required String townIntro,
    String? iconUrl,
    String? splashUrl,
  }) async {
    _syncStatus = 'syncing';
    notifyListeners();
    final RemoteAppConfig cfg = (_remoteConfig ?? RemoteAppConfig())
      ..title = title
      ..subtitle = subtitle
      ..heroTitle = heroTitle
      ..heroSubtitle = heroSubtitle
      ..announcement = announcement
      ..councilNotice = councilNotice
      ..townIntro = townIntro
      ..iconUrl = iconUrl
      ..splashUrl = splashUrl
      ..updatedAt = DateTime.now().toUtc().toIso8601String();
    _remoteConfig = cfg;
    await _storage.saveRemoteConfig(cfg);
    notifyListeners();
    if (!cloudEnabled) {
      _syncStatus = 'local';
      _lastSyncAt = DateTime.now().toIso8601String();
      notifyListeners();
      return true;
    }
    final bool ok = await _cloud.publishConfig(cfg);
    _syncStatus = ok ? 'synced' : 'error';
    if (ok) _lastSyncAt = DateTime.now().toIso8601String();
    notifyListeners();
    return ok;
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

  @override
  void dispose() {
    _pullTimer?.cancel();
    super.dispose();
  }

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
