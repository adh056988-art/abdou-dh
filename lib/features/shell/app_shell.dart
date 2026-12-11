import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/heritage_pattern.dart';
import '../../core/widgets/page_header.dart';
import '../council/council_screen.dart';
import '../heritage/heritage_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../programs/programs_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const List<Widget> _screens = <Widget>[
    HomeScreen(),
    ProgramsScreen(),
    CouncilScreen(),
    HeritageScreen(),
    ProfileScreen(),
  ];

  static const List<_NavItem> _items = <_NavItem>[
    _NavItem('الرئيسية', Icons.home_outlined, Icons.home, 'عشيرة المخارجة - تجنينت'),
    _NavItem('البرامج', Icons.event_note_outlined, Icons.event_note,
        'مبادرات العشيرة والتنبيهات'),
    _NavItem('المجلس', Icons.groups_outlined, Icons.groups,
        'الأعيان والقرارات'),
    _NavItem('تراثنا', Icons.auto_stories_outlined, Icons.auto_stories,
        'الأنساب والعادات'),
    _NavItem('حسابي', Icons.person_outline, Icons.person,
        'بيانات العضو'),
  ];

  Widget _pageWithHeader(int index) {
    if (index == 0) return _screens[0];
    return Column(
      children: [
        PageHeader(
          title: _items[index].label,
          subtitle: _items[index].subtitle,
        ),
        Expanded(child: _screens[index]),
      ],
    );
  }

  void _select(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.sizeOf(context).width >= 768;
    final Widget pages = IndexedStack(
      index: _index,
      children: [
        for (int i = 0; i < _screens.length; i++) _pageWithHeader(i),
      ],
    );

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            _DesktopSidebar(
              items: _items,
              currentIndex: _index,
              onSelect: _select,
            ),
            Expanded(
              child: ColoredBox(color: AppColors.sand, child: pages),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: pages,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        height: 70,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        indicatorColor: AppColors.goldSoft,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          for (final _NavItem item in _items)
            NavigationDestination(
              icon: Icon(item.icon, color: AppColors.muted),
              selectedIcon: Icon(item.activeIcon, color: AppColors.teal),
              label: item.label,
            ),
        ],
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.items,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<_NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 268,
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HeritagePattern(height: 10),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.sand,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.gold, width: 2),
                    ),
                    child: const Icon(Icons.mosque, color: AppColors.teal),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'عشيرة المخارجة',
                          style: GoogleFonts.cairo(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'تجنينت - العطف',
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
            ),
            const Divider(color: Color(0x33FFFFFF), height: 1),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: items.length,
                itemBuilder: (BuildContext context, int index) {
                  final bool selected = index == currentIndex;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: selected
                          ? Colors.white.withAlpha(30)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => onSelect(index),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected
                                  ? AppColors.gold.withAlpha(150)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                selected ? items[index].activeIcon : items[index].icon,
                                color: selected ? AppColors.gold : Colors.white70,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                items[index].label,
                                style: GoogleFonts.cairo(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(color: Color(0x33FFFFFF), height: 1),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                'النسخة 1.0.0',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(color: Colors.white54, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon, this.activeIcon, this.subtitle);

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String subtitle;
}
