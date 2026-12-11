import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/services/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../data/clan_data.dart';

class TourScreen extends StatefulWidget {
  const TourScreen({super.key});

  @override
  State<TourScreen> createState() => _TourScreenState();
}

class _TourScreenState extends State<TourScreen> {
  Landmark _selected = ClanData.landmarks[0];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('اكتشف تجنينت - العطف')),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isWide = constraints.maxWidth >= 900;

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: _buildMapColumn(),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(0, 20, 20, 20),
                      child: _buildDetails(),
                    ),
                  ),
                ],
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildMapColumn(),
                const SizedBox(height: 16),
                _buildDetails(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMapColumn() {
    final AppState appState = context.watch<AppState>();
    final String? remoteTour = appState.remoteMedia
        .where((m) => m.kind == 'tour' && m.url.isNotEmpty)
        .map((m) => m.url)
        .firstOrNull;
    final Widget mapImage = remoteTour != null
        ? Image.network(
            remoteTour,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Image.asset(
              'assets/images/tajnint_map.jpg',
              fit: BoxFit.cover,
            ),
          )
        : Image.asset(
            'assets/images/tajnint_map.jpg',
            fit: BoxFit.cover,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'اضغط على أي علامة في الخريطة لعرض تاريخ المعلم.',
          style: GoogleFonts.cairo(
            fontSize: 12.5,
            color: AppColors.muted,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints map) {
                final double width = map.maxWidth;
                final double height = map.maxHeight;

                return Stack(
                  children: [
                    Positioned.fill(
                      child: mapImage,
                    ),
                    for (final Landmark item in ClanData.landmarks)
                      Positioned(
                        left: item.dx * width - 24,
                        top: item.dy * height - 24,
                        child: _Pin(
                          landmark: item,
                          selected: item.id == _selected.id,
                          onTap: () => setState(() => _selected = item),
                        ),
                      ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.gold.withAlpha(140),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final Landmark item in ClanData.landmarks)
              ChoiceChip(
                label: Text(item.name),
                selected: item.id == _selected.id,
                onSelected: (_) => setState(() => _selected = item),
                selectedColor: AppColors.teal,
                backgroundColor: Colors.white,
                side: BorderSide(
                  color: item.id == _selected.id
                      ? AppColors.teal
                      : AppColors.sandDark,
                ),
                showCheckmark: false,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                labelStyle: GoogleFonts.cairo(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: item.id == _selected.id ? Colors.white : AppColors.slate,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetails() {
    final AppState appState = context.watch<AppState>();
    final bool favorite = appState.isFavorite(_selected.id);

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  _selected.category,
                  style: GoogleFonts.cairo(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.teal,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'حفظ المعلم',
                onPressed: () => appState.toggleFavorite(_selected.id),
                icon: Icon(
                  favorite ? Icons.bookmark : Icons.bookmark_border,
                  color: favorite ? AppColors.gold : AppColors.muted,
                ),
              ),
            ],
          ),
          Text(
            _selected.name,
            style: GoogleFonts.cairo(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.teal,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selected.description,
            style: GoogleFonts.cairo(
              fontSize: 13,
              height: 1.9,
              color: AppColors.slate,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.headphones_outlined,
                size: 18,
                color: AppColors.gold,
              ),
              const SizedBox(width: 8),
              Text(
                'سرد المعلم',
                style: GoogleFonts.cairo(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _selected.narration,
            style: GoogleFonts.cairo(
              fontSize: 12.5,
              height: 2,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'السرد النصي معروض أعلاه. لتشغيل الصوت أضف ملفات السرد إلى assets/audio.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('تشغيل السرد الصوتي'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.landmark,
    required this.selected,
    required this.onTap,
  });

  final Landmark landmark;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: selected ? AppColors.teal : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.gold : AppColors.teal,
            width: 2.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          landmark.icon,
          size: 22,
          color: selected ? Colors.white : AppColors.teal,
        ),
      ),
    );
  }
}
