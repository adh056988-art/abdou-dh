import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_title.dart';
import '../../data/clan_data.dart';

class HeritageScreen extends StatefulWidget {
  const HeritageScreen({super.key});

  @override
  State<HeritageScreen> createState() => _HeritageScreenState();
}

class _HeritageScreenState extends State<HeritageScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String query = _query.trim();

    final List<FamilyBranch> branches = ClanData.familyTree.where((FamilyBranch b) {
      if (query.isEmpty) return true;
      return b.name.contains(query) ||
          b.description.contains(query) ||
          b.families.any((String f) => f.contains(query));
    }).toList();

    final List<HeritageItem> customs = ClanData.heritage.where((HeritageItem h) {
      if (query.isEmpty) return true;
      return h.title.contains(query) || h.description.contains(query);
    }).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            TextField(
              controller: _controller,
              onChanged: (String value) => setState(() => _query = value),
              decoration: InputDecoration(
                isDense: true,
                hintText: 'ابحث في العائلات أو العادات...',
                prefixIcon: const Icon(Icons.search, color: AppColors.muted),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close, size: 18),
                      ),
              ),
            ),
            const SizedBox(height: 18),
            const SectionTitle(
              title: 'دليل العائلات والأنساب',
              icon: Icons.account_tree_outlined,
            ),
            if (branches.isEmpty)
              _emptyText('لا يوجد فرع بهذا الاسم.')
            else
              for (final FamilyBranch branch in branches)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                        splashColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        shape: const Border(),
                        collapsedShape: const Border(),
                        iconColor: AppColors.teal,
                        collapsedIconColor: AppColors.teal,
                        leading: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppColors.sand,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(
                            Icons.family_restroom_outlined,
                            color: AppColors.teal,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          branch.name,
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate,
                          ),
                        ),
                        subtitle: Text(
                          branch.description,
                          style: GoogleFonts.cairo(
                            fontSize: 11.5,
                            height: 1.6,
                            color: AppColors.muted,
                          ),
                        ),
                        children: [
                          for (final String family in branch.families)
                            ListTile(
                              dense: true,
                              leading: const Icon(
                                Icons.subdirectory_arrow_left,
                                color: AppColors.gold,
                                size: 18,
                              ),
                              title: Text(
                                family,
                                style: GoogleFonts.cairo(
                                  fontSize: 12.5,
                                  color: AppColors.slate,
                                ),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.sand,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'عائلة',
                                  style: GoogleFonts.cairo(
                                    fontSize: 10,
                                    color: AppColors.teal,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 6),
                        ],
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 20),
            const SectionTitle(
              title: 'من عادات وتقاليد تجنينت',
              icon: Icons.auto_stories_outlined,
            ),
            if (customs.isEmpty) _emptyText('لا توجد نتيجة في العادات.'),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final int columns = constraints.maxWidth < 600 ? 1 : 2;
                final double itemWidth =
                    (constraints.maxWidth - (columns - 1) * 12) / columns;

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final HeritageItem item in customs)
                      SizedBox(
                        width: itemWidth,
                        child: AppCard(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: AppColors.goldSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  item.icon,
                                  color: AppColors.teal,
                                  size: 21,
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
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.slate,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.description,
                                      style: GoogleFonts.cairo(
                                        fontSize: 12,
                                        height: 1.8,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.cairo(fontSize: 12.5, color: AppColors.muted),
      ),
    );
  }
}
