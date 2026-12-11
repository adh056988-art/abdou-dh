import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// إعدادات قاعدة البيانات السحابية المشتركة مع لوحة التحكم.
/// ضع بيانات مشروعك هنا (أو مرّرها من لوحة التحكم عند التفعيل).
/// إذا بقيت فارغة يعمل التطبيق بالبيانات المحلية كما هو الآن، دون أي كسر.
class CloudConfig {
  /// "supabase" | "firebase" | "off"
  static const String provider = 'off';

  // Supabase
  static const String supabaseUrl = '';
  static const String supabaseAnonKey = '';

  // Firebase Realtime Database
  static const String firebaseDatabaseURL = '';
}

bool get cloudEnabled =>
    (CloudConfig.provider == 'supabase' &&
        CloudConfig.supabaseUrl.isNotEmpty &&
        CloudConfig.supabaseAnonKey.isNotEmpty) ||
    (CloudConfig.provider == 'firebase' &&
        CloudConfig.firebaseDatabaseURL.isNotEmpty);

/// إعدادات التطبيق الحيّة القادمة من لوحة التحكم (تُخزَّن محلياً كاحتياطي).
class RemoteAppConfig {
  String? title;
  String? subtitle;
  String? shortName;
  String? heroTitle;
  String? heroSubtitle;
  String? announcement;
  String? councilNotice;
  String? townIntro;
  String? iconUrl;
  String? splashUrl;
  String? updatedAt;

  RemoteAppConfig();

  factory RemoteAppConfig.fromJson(Map<String, dynamic> j) {
    String? s(String k) => j[k]?.toString();
    return RemoteAppConfig()
      ..title = s('title')
      ..subtitle = s('subtitle')
      ..shortName = s('short_name')
      ..heroTitle = s('hero_title')
      ..heroSubtitle = s('hero_subtitle')
      ..announcement = s('announcement')
      ..councilNotice = s('council_notice')
      ..townIntro = s('town_intro')
      ..iconUrl = s('icon_url')
      ..splashUrl = s('splash_url')
      ..updatedAt = s('updated_at');
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'subtitle': subtitle,
        'short_name': shortName,
        'hero_title': heroTitle,
        'hero_subtitle': heroSubtitle,
        'announcement': announcement,
        'council_notice': councilNotice,
        'town_intro': townIntro,
        'icon_url': iconUrl,
        'splash_url': splashUrl,
        'updated_at': updatedAt,
      };
}

class RemoteMedia {
  final String id;
  final String url;
  final String title;
  final String kind; // hero | tour | program | banner
  final int sort;

  const RemoteMedia({
    required this.id,
    required this.url,
    required this.title,
    required this.kind,
    required this.sort,
  });

  factory RemoteMedia.fromSupabase(Map<String, dynamic> j) => RemoteMedia(
        id: j['id']?.toString() ?? '',
        url: j['url']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        kind: j['kind']?.toString() ?? 'banner',
        sort: (j['sort_order'] as num?)?.toInt() ?? 0,
      );

  factory RemoteMedia.fromFirebase(Map<String, dynamic> j) => RemoteMedia(
        id: j['id']?.toString() ?? '',
        url: j['url']?.toString() ?? '',
        title: j['title']?.toString() ?? '',
        kind: j['kind']?.toString() ?? 'banner',
        sort: (j['sort'] as num?)?.toInt() ?? 0,
      );
}

/// خدمة المزامنة الحية مع لوحة تحكم «عشيرة المخارجة - تجنينت»:
/// - تجلب العنوان الرئيسي والفرعي والأيقونة وصور الوسط والنصوص من السحابة.
/// - تُسجّل العضو الجديد في جدول members ليصل المديرَ فوراً في اللوحة.
/// - ترفع نبض «متصل الآن / آخر ظهور» والزيارات.
class CloudSyncService {
  SupabaseClient? _supabase;

  Future<void> init() async {
    if (!cloudEnabled) return;
    if (CloudConfig.provider == 'supabase') {
      try {
        await Supabase.initialize(
          url: CloudConfig.supabaseUrl,
          anonKey: CloudConfig.supabaseAnonKey,
        );
        _supabase = Supabase.instance.client;
      } catch (_) {
        _supabase = null;
      }
    }
  }

  bool get isSupabase => CloudConfig.provider == 'supabase' && _supabase != null;
  bool get isFirebase => CloudConfig.provider == 'firebase';

  /// جلب إعدادات التطبيق الحيّة (العنوان، الأيقونة، النصوص...) من السحابة.
  Future<RemoteAppConfig?> fetchConfig() async {
    try {
      if (isSupabase) {
        final row = await _supabase!
            .from('app_config')
            .select()
            .eq('id', 'main')
            .maybeSingle();
        if (row == null) return null;
        return RemoteAppConfig.fromJson(row);
      }
      if (isFirebase) {
        final uri = Uri.parse(
            '${CloudConfig.firebaseDatabaseURL.replaceAll(RegExp(r'/$'), '')}/app_config/main.json');
        final res = await http.get(uri);
        if (res.statusCode != 200) return null;
        final j = jsonDecode(res.body) as Map<String, dynamic>?;
        if (j == null) return null;
        return RemoteAppConfig.fromJson(j);
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// جلب الصور التوضيحية في الوسط من السحابة بالترتيب.
  Future<List<RemoteMedia>> fetchMedia() async {
    try {
      if (isSupabase) {
        final rows = await _supabase!
            .from('media')
            .select()
            .order('sort_order', ascending: true);
        return rows.map((r) => RemoteMedia.fromSupabase(r)).toList();
      }
      if (isFirebase) {
        final uri = Uri.parse(
            '${CloudConfig.firebaseDatabaseURL.replaceAll(RegExp(r'/$'), '')}/media.json');
        final res = await http.get(uri);
        if (res.statusCode != 200) return <RemoteMedia>[];
        final raw = jsonDecode(res.body);
        final list = <Map<String, dynamic>>[];
        if (raw is List) {
          for (final e in raw) {
            if (e is Map) list.add(Map<String, dynamic>.from(e));
          }
        } else if (raw is Map) {
          raw.forEach((_, v) {
            if (v is Map) list.add(Map<String, dynamic>.from(v));
          });
        }
        final out = list.map(RemoteMedia.fromFirebase).toList()
          ..sort((a, b) => a.sort.compareTo(b.sort));
        return out;
      }
    } catch (_) {
      return <RemoteMedia>[];
    }
    return <RemoteMedia>[];
  }

  /// تسجيل عضو جديد في السحابة — يصل مديرَ اللوحة فوراً كتسجيل منتظر.
  Future<void> registerMember({
    required String id,
    required String name,
    required String branch,
    required String phone,
    String role = 'عضو',
  }) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      if (isSupabase) {
        await _supabase!.from('members').upsert(<String, dynamic>{
          'id': id,
          'name': name,
          'branch': branch,
          'role': role,
          'phone': phone,
          'status': 'pending',
          'online': true,
          'created_at': now,
          'last_seen_at': now,
        });
      } else if (isFirebase) {
        final uri = Uri.parse(
            '${CloudConfig.firebaseDatabaseURL.replaceAll(RegExp(r'/$'), '')}/members/$id.json');
        await http.put(
          uri,
          headers: const <String, String>{'Content-Type': 'application/json'},
          body: jsonEncode(<String, dynamic>{
            'id': id,
            'name': name,
            'branch': branch,
            'role': role,
            'phone': phone,
            'status': 'pending',
            'online': true,
            'created_at': now,
            'last_seen_at': now,
          }),
        );
      }
    } catch (_) {
      // التسجيل المحلي يبقى محفوظاً دائماً؛ السحابة إضافية فقط.
    }
  }

  /// نبض الحضور: يُستدعى عند فتح التطبيق لتحديث «متصل الآن / آخر ظهور».
  Future<void> touchPresence(String memberId) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();
      if (isSupabase) {
        await _supabase!
            .from('members')
            .update(<String, dynamic>{'online': true, 'last_seen_at': now}).eq(
                'id', memberId);
      } else if (isFirebase) {
        final base =
            CloudConfig.firebaseDatabaseURL.replaceAll(RegExp(r'/$'), '');
        await http.patch(
          Uri.parse('$base/members/$memberId.json'),
          headers: const <String, String>{'Content-Type': 'application/json'},
          body: jsonEncode(<String, dynamic>{
            'online': true,
            'last_seen_at': now,
          }),
        );
      }
    } catch (_) {}
  }

  /// بثّ حي: إعدادات جديدة من اللوحة تصل التطبيق دون إعادة تحميل.
  Stream<RemoteAppConfig?> watchConfig() {
    if (!isSupabase) return const Stream<RemoteAppConfig?>.empty();
    return _supabase!
        .from('app_config')
        .stream(primaryKey: <String>['id'])
        .eq('id', 'main')
        .map((rows) =>
            rows.isEmpty ? null : RemoteAppConfig.fromJson(rows.first));
  }

  /// بثّ حي لصور الوسط: أي تغيير في اللوحة يصل التطبيق فوراً.
  Stream<List<RemoteMedia>> watchMedia() {
    if (!isSupabase) return const Stream<List<RemoteMedia>>.empty();
    return _supabase!
        .from('media')
        .stream(primaryKey: <String>['id'])
        .order('sort_order')
        .map((rows) => rows.map(RemoteMedia.fromSupabase).toList());
  }

  /// نشر الإعدادات من داخل التطبيق إلى السحابة.
  /// بعدها يقرأها كل من عنده التطبيق ويتحدّث تلقائياً.
  Future<bool> publishConfig(RemoteAppConfig config) async {
    if (!cloudEnabled) return false;
    try {
      await init();
      final Map<String, dynamic> payload = config.toJson()
        ..remove('updated_at');
      payload['updated_at'] = DateTime.now().toUtc().toIso8601String();
      if (isSupabase) {
        await _supabase!.from('app_config').upsert(
          <String, dynamic>{'id': 'main', ...payload},
          onConflict: 'id',
        );
        return true;
      }
      if (isFirebase) {
        final uri = Uri.parse(
            '${CloudConfig.firebaseDatabaseURL.replaceAll(RegExp(r'/$'), '')}/app_config/main.json');
        final res = await http.put(
          uri,
          headers: const <String, String>{'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        );
        return res.statusCode >= 200 && res.statusCode < 300;
      }
    } catch (_) {
      return false;
    }
    return false;
  }
}
