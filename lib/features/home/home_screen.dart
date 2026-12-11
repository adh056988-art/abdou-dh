import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/heritage_pattern.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/section_title.dart';
import '../../data/clan_data.dart';
import '../council/council_screen.dart';
import '../heritage/heritage_screen.dart';
import '../programs/programs_screen.dart';
import '../settings/settings_screen.dart';
import '../tour/tour_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _open(Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  List<_SearchHit> _searchHits() {
    final String query = _query.trim();
    if (query.isEmpty) return const <_SearchHit>[];

    final List<_SearchHit> hits = <_SearchHit>[];

    for (final Landmark item in ClanData.landmarks) {
      if (item.name.contains(query) || item.description.contains(query)) {
        hits.add(_SearchHit(
          item.name,
          'جولة تجنينت - ${item.category}',
          Icons.place_outlined,
          () => _open(const TourScreen()),
        ));
      }
    }

    for (final ClanProgram item in ClanData.programs) {
      if (item.title.contains(query) || item.description.contains(query)) {
        hits.add(_SearchHit(
          item.title,
          'البرامج - ${item.category}',
          item.icon,
          () => _open(
            const AppPage(title: 'البرامج والأنشطة', child: ProgramsScreen()),
          ),
        ));
      }
    }

    for (final HeritageItem item in ClanData.heritage) {
      if (item.title.contains(query) || item.description.contains(query)) {
        hits.add(_SearchHit(
          item.title,
          'تراثنا - عادات تجنينت',
          item.icon,
          () => _open(
            const AppPage(title: 'تراثنا', child: HeritageScreen()),
          ),
        ));
      }
    }

    for (final FamilyBranch item in ClanData.familyTree) {
      if (item.name.contains(query) || item.description.contains(query)) {
        hits.add(_SearchHit(
          item.name,
          'دليل العائلات',
          Icons.account_tree_outlined,
          () => _open(
            const AppPage(title: 'دليل العائلات', child: HeritageScreen()),
          ),
        ));
      }
    }

    for (final NewsItem item in ClanData.news) {
      if (item.title.contains(query) || item.summary.contains(query)) {
        hits.add(_SearchHit(
          item.title,
          'أخبار العشيرة - ${item.date}',
          Icons.campaign_outlined,
          () {},
        ));
      }
    }

    return hits;
  }

  void _showFundSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.savings_outlined, color: AppColors.gold),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'صندوق التضامن والأوقاف',
                        style: GoogleFonts.cairo(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.slate,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'صندوق العشيرة يساعد العائلات في العلاج، التعليم، والظروف الطارئة. '
                  'تُقدَّم الطلبات إلى أمين الصندوق، ويُبت فيها في جلسة المجلس الشهرية وفق محضر مكتوب.',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    height: 1.9,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 18),
                _FundRow(label: 'أمين الصندوق', value: 'الحاج مسعود بن علي'),
                _FundRow(label: 'موعد الجلسة', value: 'أول سبت من كل شهر'),
                _FundRow(label: 'طريقة المساهمة', value: 'اشتراك سنوي + تبرعات'),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'للتبرع أو طلب مساعدة تواصل مع أمين الصندوق في دار العشيرة.',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.call_outlined),
                    label: const Text('التواصل مع أمين الصندوق'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<_FeatureSpec> _features() {
    return <_FeatureSpec>[
      _FeatureSpec(
        title: 'تاريخ العشيرة وأصولها',
        icon: Icons.history_edu_outlined,
        onTap: () => _open(
          const AppPage(title: 'تاريخ العشيرة وأصولها', child: HistoryScreen()),
        ),
      ),
      _FeatureSpec(
        title: 'دليل العائلات والأنساب',
        icon: Icons.account_tree_outlined,
        onTap: () => _open(
          const AppPage(title: 'دليل العائلات والأنساب', child: HeritageScreen()),
        ),
      ),
      _FeatureSpec(
        title: 'المجلس العشائري والأعيان',
        icon: Icons.groups_outlined,
        onTap: () => _open(
          const AppPage(title: 'المجلس العشائري والأعيان', child: CouncilScreen()),
        ),
      ),
      _FeatureSpec(
        title: 'البرامج والأنشطة الاجتماعية',
        icon: Icons.event_note_outlined,
        onTap: () => _open(
          const AppPage(title: 'البرامج والأنشطة الاجتماعية', child: ProgramsScreen()),
        ),
      ),
      _FeatureSpec(
        title: 'جولة افتراضية في تجنينت',
        icon: Icons.travel_explore_outlined,
        onTap: () => _open(const TourScreen()),
      ),
      _FeatureSpec(
        title: 'صندوق التضامن والأوقاف',
        icon: Icons.volunteer_activism_outlined,
        onTap: _showFundSheet,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final int columns = width < 600 ? 2 : 3;
    final AppState appState = context.watch<AppState>();

    return Column(
      children: [
        _buildHeader(width),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      width < 600 ? 16 : 28,
                      18,
                      width < 600 ? 16 : 28,
                      32,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_query.trim().isNotEmpty)
                          _buildSearchResults()
                        else ...[
                          _buildHero(),
                          const SizedBox(height: 22),
                          const SectionTitle(
                            title: 'أقسام التطبيق',
                            icon: Icons.dashboard_outlined,
                          ),
                          _buildFeatures(columns),
                          const SizedBox(height: 26),
                          const SectionTitle(
                            title: 'آخر أخبار العشيرة',
                            icon: Icons.newspaper_outlined,
                          ),
                          _buildNews(),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(double width) {
    final AppState appState = context.watch<AppState>();
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      child: Column(
        children: [
          const HeritagePattern(height: 8),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.sand,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.gold, width: 2),
                        ),
                        child: ClipOval(
                          child: appState.iconUrl != null &&
                                  appState.iconUrl!.isNotEmpty
                              ? Image.network(
                                  appState.iconUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.mosque,
                                    color: AppColors.teal,
                                    size: 24,
                                  ),
                                )
                              : const Icon(
                                  Icons.mosque,
                                  color: AppColors.teal,
                                  size: 24,
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appState.appTitle,
                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              appState.appSubtitle,
                              style: GoogleFonts.cairo(
                                color: AppColors.goldSoft,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'المجلس',
                        onPressed: () => _open(
                          const AppPage(
                            title: 'المجلس العشائري والأعيان',
                            child: CouncilScreen(),
                          ),
                        ),
                        icon: const Icon(
                          Icons.groups_outlined,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        tooltip: 'الإعدادات',
                        onPressed: () => _open(const SettingsScreen()),
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (String value) => setState(() => _query = value),
                    style: GoogleFonts.cairo(fontSize: 14),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'ابحث في العشيرة، المعالم، البرامج...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.muted,
                      ),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close, size: 18),
                            ),
                      filled: true,
                      fillColor: Colors.white.withAlpha(240),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    final AppState appState = context.read<AppState>();
    final String? remoteHero = appState.remoteMedia
        .where((m) => m.kind == 'hero' && m.url.isNotEmpty)
        .map((m) => m.url)
        .firstOrNull;
    final Widget heroImage;
    if (remoteHero != null) {
      heroImage = Image.network(
        remoteHero,
        height: 210,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/images/hero_tajnint.jpg',
          height: 210,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      );
    } else {
      heroImage = Image.asset(
        'assets/images/hero_tajnint.jpg',
        height: 210,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        children: [
          heroImage,
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppColors.tealDark.withAlpha(235),
                    AppColors.tealDark.withAlpha(60),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            right: 18,
            left: 18,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appState.heroTitle,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontSize: 18,
                    height: 1.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  appState.heroSubtitle,
                  style: GoogleFonts.cairo(
                    color: AppColors.goldSoft,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatures(int columns) {
    final List<_FeatureSpec> features = _features();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: features.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: columns == 2 ? 1.02 : 1.15,
      ),
      itemBuilder: (BuildContext context, int index) {
        final _FeatureSpec feature = features[index];
        return AppCard(
          onTap: feature.onTap,
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(feature.icon, color: AppColors.teal, size: 26),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: Text(
                  feature.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.cairo(
                    fontSize: 13,
                    height: 1.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNews() {
    final AppState appState = context.watch<AppState>();
    return Column(
      children: [
        for (final NewsItem item in ClanData.news)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.sand,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.campaign_outlined,
                      color: AppColors.gold,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.summary,
                          style: GoogleFonts.cairo(
                            fontSize: 12.5,
                            height: 1.7,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.date,
                          style: GoogleFonts.cairo(
                            fontSize: 11,
                            color: AppColors.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'عن تجنينت',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.teal,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                appState.remoteConfig?.townIntro ?? ClanData.townIntro,
                style: GoogleFonts.cairo(
                  fontSize: 12.5,
                  height: 1.9,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    final List<_SearchHit> hits = _searchHits();

    if (hits.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            const Icon(Icons.search_off, size: 44, color: AppColors.muted),
            const SizedBox(height: 10),
            Text(
              'لا نتائج عن «${_query.trim()}».',
              style: GoogleFonts.cairo(color: AppColors.muted),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            'نتائج البحث (${hits.length})',
            style: GoogleFonts.cairo(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.teal,
            ),
          ),
        ),
        for (final _SearchHit hit in hits)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              padding: const EdgeInsets.all(12),
              onTap: hit.onTap,
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.sand,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(hit.icon, color: AppColors.teal, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hit.title,
                          style: GoogleFonts.cairo(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate,
                          ),
                        ),
                        Text(
                          hit.subtitle,
                          style: GoogleFonts.cairo(
                            fontSize: 11.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_left,
                    color: AppColors.muted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _FundRow extends StatelessWidget {
  const _FundRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: GoogleFonts.cairo(
              fontSize: 13,
              color: AppColors.muted,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.cairo(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.slate,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureSpec {
  const _FeatureSpec({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;
}

class _SearchHit {
  const _SearchHit(this.title, this.subtitle, this.icon, this.onTap);

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
}
