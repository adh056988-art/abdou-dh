import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/services/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';

/// صفحة الإعدادات داخل التطبيق.
/// تنشر التعديلات في السحابة، فتصل إلى كل من عنده التطبيق على شبكة العشيرة.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const String _appDownloadUrl =
      'https://github.com/adh056988-art/abdou-dh/releases';
  static const String _adminPanelUrl =
      'https://adh056988-art.github.io/abdou-dh/clan-admin/';
  late final TextEditingController _title;
  late final TextEditingController _subtitle;
  late final TextEditingController _heroTitle;
  late final TextEditingController _heroSubtitle;
  late final TextEditingController _announcement;
  late final TextEditingController _notice;
  late final TextEditingController _townIntro;
  late final TextEditingController _iconUrl;
  late final TextEditingController _splashUrl;

  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final AppState s = context.read<AppState>();
    _title = TextEditingController(text: s.appTitle);
    _subtitle = TextEditingController(text: s.appSubtitle);
    _heroTitle = TextEditingController(text: s.heroTitle);
    _heroSubtitle = TextEditingController(text: s.heroSubtitle);
    _announcement = TextEditingController(text: s.announcement);
    _notice = TextEditingController(text: s.councilNotice);
    _townIntro = TextEditingController(
      text: s.remoteConfig?.townIntro ?? _fallbackIntro,
    );
    _iconUrl = TextEditingController(text: s.iconUrl ?? '');
    _splashUrl = TextEditingController(text: s.splashUrl ?? '');
  }

  static const String _fallbackIntro =
      'تجنينت (العطف) بلدة قديمة من بلدات وادي مزاب بغرداية، بُنيت على شكل هرمي حول مسجدها العتيق، وتُعرف بأزقتها الضيقة وواحات نخيلها ونظامها المائي العريق.';

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    _heroTitle.dispose();
    _heroSubtitle.dispose();
    _announcement.dispose();
    _notice.dispose();
    _townIntro.dispose();
    _iconUrl.dispose();
    _splashUrl.dispose();
    super.dispose();
  }

  String _statusText(AppState s) {
    switch (s.syncStatus) {
      case 'synced':
        return 'متزامن — آخر تحديث وصل للجميع';
      case 'syncing':
        return 'جارٍ النشر…';
      case 'error':
        return 'تعذّر الاتصال بالسحابة';
      default:
        return 'وضع محلي — التعديلات على هذا الجهاز فقط';
    }
  }

  Color _statusColor(AppState s) {
    switch (s.syncStatus) {
      case 'synced':
        return const Color(0xFF1B8A5A);
      case 'syncing':
        return AppColors.gold;
      case 'error':
        return const Color(0xFFC0392B);
      default:
        return AppColors.muted;
    }
  }

  Future<void> _publish() async {
    final AppState s = context.read<AppState>();
    if (_title.text.trim().isEmpty) {
      _say('اكتب عنوان التطبيق أولاً');
      return;
    }
    setState(() => _busy = true);
    final bool ok = await s.publishConfig(
      title: _title.text.trim(),
      subtitle: _subtitle.text.trim(),
      heroTitle: _heroTitle.text.trim(),
      heroSubtitle: _heroSubtitle.text.trim(),
      announcement: _announcement.text.trim(),
      councilNotice: _notice.text.trim(),
      townIntro: _townIntro.text.trim(),
      iconUrl: _iconUrl.text.trim().isEmpty ? null : _iconUrl.text.trim(),
      splashUrl: _splashUrl.text.trim().isEmpty ? null : _splashUrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!s.isCloudOn) {
      _say('حُفظت الإعدادات على هذا الجهاز. فعّل السحابة ليراها الجميع.');
    } else if (ok) {
      _say('نُشر التحديث — سيظهر عند كل من عنده التطبيق');
    } else {
      _say('تعذّر النشر. تحقق من الاتصال بإعدادات السحابة.');
    }
  }

  Future<void> _pull() async {
    final AppState s = context.read<AppState>();
    setState(() => _busy = true);
    final bool ok = await s.refreshFromCloud();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _title.text = s.appTitle;
      _subtitle.text = s.appSubtitle;
      _heroTitle.text = s.heroTitle;
      _heroSubtitle.text = s.heroSubtitle;
      _announcement.text = s.announcement;
      _notice.text = s.councilNotice;
      _townIntro.text = s.remoteConfig?.townIntro ?? _fallbackIntro;
      _iconUrl.text = s.iconUrl ?? '';
      _splashUrl.text = s.splashUrl ?? '';
      _say('حُدّثت البيانات من السحابة');
    } else {
      _say(s.isCloudOn
          ? 'لا توجد بيانات أو تعذّر الاتصال'
          : 'السحابة غير مفعّلة على هذا التطبيق');
    }
  }

  void _say(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _field(String label, TextEditingController c, {int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        minLines: lines,
        maxLines: lines == 1 ? 1 : lines + 2,
        style: GoogleFonts.cairo(fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.cairo(fontSize: 13.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = context.watch<AppState>();
    final bool wide = MediaQuery.sizeOf(context).width >= 760;

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 28 : 16,
            vertical: 18,
          ),
          children: [
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        s.isCloudOn ? Icons.cloud_done : Icons.cloud_off,
                        color: _statusColor(s),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusText(s),
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.w700,
                            color: _statusColor(s),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.isCloudOn
                        ? 'أي تعديل تنشره هنا يصل فوراً إلى كل من عنده التطبيق على شبكة العشيرة.'
                        : 'فعّل السحابة من لوحة التحكم ليصل كل تعديل إلى كل الأجهزة.',
                    style: GoogleFonts.cairo(
                      fontSize: 12.5,
                      height: 1.8,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _pull,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('تحديث الآن من السحابة'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'اسم التطبيق',
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.teal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _field('العنوان الرئيسي', _title),
                  _field('العنوان الفرعي', _subtitle),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'نصوص الشاشة الرئيسية',
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.teal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _field('عنوان الترحيب', _heroTitle),
                  _field('النص تحت الترحيب', _heroSubtitle, lines: 2),
                  _field('الإعلان / التنبيه', _announcement, lines: 2),
                  _field('تنبيه المجلس', _notice, lines: 2),
                  _field('نبذة تجنينت', _townIntro, lines: 4),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الصور',
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.teal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'الصق رابط صورة من الإنترنت. اتركه فارغاً ليبقى الافتراضي.',
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _field('رابط أيقونة التطبيق', _iconUrl),
                  _field('رابط صورة الافتتاح', _splashUrl),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'روابط التطبيق',
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.teal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'شارك هذا الرابط مع الأعضاء لتحميل التطبيق من GitHub:',
                    style: GoogleFonts.cairo(fontSize: 12.5, color: AppColors.muted),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    _appDownloadUrl,
                    style: GoogleFonts.cairo(fontSize: 13, color: AppColors.teal),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'رابط لوحة تحكم المدير (QR يعمل من الهاتف):',
                    style: GoogleFonts.cairo(fontSize: 12.5, color: AppColors.muted),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    _adminPanelUrl,
                    style: GoogleFonts.cairo(fontSize: 13, color: AppColors.teal),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _busy ? null : _publish,
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.publish_outlined),
              label: Text(
                s.isCloudOn ? 'نشر التحديث لكل الأعضاء' : 'حفظ التحديث',
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'التعديلات تظهر فوراً في هذا التطبيق، وعند بقية الأعضاء عند فتح التطبيق أو خلال لحظات إن كان مفتوحاً.',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 12,
                height: 1.9,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
