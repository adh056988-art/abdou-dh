import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_title.dart';
import '../../data/clan_data.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  String _branch = ClanData.branches.first;
  MemberRole _role = MemberRole.member;
  bool _editing = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _startEditing(MemberProfile profile) {
    _nameController.text = profile.name;
    _phoneController.text = profile.phone;
    _branch = ClanData.branches.contains(profile.branch)
        ? profile.branch
        : ClanData.branches.first;
    _role = profile.role;
    setState(() => _editing = true);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final AppState appState = context.read<AppState>();
    await appState.saveProfile(
      MemberProfile(
        name: _nameController.text.trim(),
        branch: _branch,
        phone: _phoneController.text.trim(),
        role: _role,
      ),
    );

    if (!mounted) return;
    setState(() => _editing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ بياناتك في هذا الجهاز.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState appState = context.watch<AppState>();
    final MemberProfile? profile = appState.profile;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            if (profile == null || _editing)
              _buildForm()
            else ...[
              _buildProfileCard(profile, appState),
              const SizedBox(height: 16),
              _buildSavedLandmarks(appState),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'تسجيل عضو العشيرة',
              style: GoogleFonts.cairo(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'البيانات تُحفظ في هذا الجهاز فقط. لا تُرسل إلى أي خادم في هذه النسخة.',
              style: GoogleFonts.cairo(
                fontSize: 12,
                height: 1.7,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'الاسم الكامل',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (String? value) {
                if (value == null || value.trim().length < 3) {
                  return 'اكتب الاسم الكامل.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _branch,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'الفرع العائلي',
                prefixIcon: Icon(Icons.account_tree_outlined),
              ),
              items: [
                for (final String branch in ClanData.branches)
                  DropdownMenuItem<String>(value: branch, child: Text(branch)),
              ],
              onChanged: (String? value) {
                if (value != null) setState(() => _branch = value);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'رقم الهاتف',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (String? value) {
                final String digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                if (digits.length < 9) return 'اكتب رقم هاتف صحيح.';
                return null;
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<MemberRole>(
              value: _role,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'الصفة في العشيرة',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              items: [
                for (final MemberRole role in MemberRole.values)
                  DropdownMenuItem<MemberRole>(
                    value: role,
                    child: Text(role.label),
                  ),
              ],
              onChanged: (MemberRole? value) {
                if (value != null) setState(() => _role = value);
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.check),
                    label: const Text('حفظ البيانات'),
                  ),
                ),
                if (_editing) ...[
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: () => setState(() => _editing = false),
                    child: const Text('إلغاء'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(MemberProfile profile, AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: AppColors.teal,
                child: Text(
                  profile.name.substring(0, 1),
                  style: GoogleFonts.cairo(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                profile.name,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${profile.role.label} • ${profile.branch}',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _ProfileStat(
                      label: 'رقم الهاتف',
                      value: profile.phone,
                    ),
                  ),
                  Container(width: 1, height: 40, color: AppColors.line),
                  Expanded(
                    child: _ProfileStat(
                      label: 'المعالم المحفوظة',
                      value: '${appState.favorites.length}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _startEditing(profile),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('تعديل البيانات'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await appState.logout();
                        if (!mounted) return;
                        _nameController.clear();
                        _phoneController.clear();
                        setState(() {
                          _editing = false;
                          _role = MemberRole.member;
                          _branch = ClanData.branches.first;
                        });
                      },
                      icon: const Icon(Icons.logout, size: 18),
                      label: const Text('تسجيل الخروج'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: AppColors.gold,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'لطلب صفة «شيخ» أو «مشرف» يتحقق منها مقرر المجلس في دار العشيرة.',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    height: 1.7,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSavedLandmarks(AppState appState) {
    final List<Landmark> saved = ClanData.landmarks
        .where((Landmark item) => appState.isFavorite(item.id))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(
          title: 'المعالم المحفوظة',
          icon: Icons.bookmark_border,
        ),
        if (saved.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Text(
              'لم تحفظ أي معلم بعد. افتح «جولة افتراضية في تجنينت» واضغط رمز الحفظ.',
              style: GoogleFonts.cairo(
                fontSize: 12.5,
                height: 1.8,
                color: AppColors.muted,
              ),
            ),
          )
        else
          for (final Landmark item in saved)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(item.icon, color: AppColors.teal, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slate,
                            ),
                          ),
                          Text(
                            item.category,
                            style: GoogleFonts.cairo(
                              fontSize: 11,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'إزالة',
                      onPressed: () => appState.toggleFavorite(item.id),
                      icon: const Icon(
                        Icons.bookmark_remove_outlined,
                        color: AppColors.gold,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.slate,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(fontSize: 11, color: AppColors.muted),
        ),
      ],
    );
  }
}
