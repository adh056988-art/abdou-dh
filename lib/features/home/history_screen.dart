import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/section_title.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static const List<_Era> _eras = <_Era>[
    _Era(
      title: 'الأصول والاستقرار',
      period: 'القرن العاشر الميلادي',
      text:
          'تعود جذور عشيرة المخارجة إلى الأسر التي استقرت في تجنينت (العطف) مع توسع بلدات وادي مزاب. '
          'سكنت العشيرة الجهة الشرقية حول المسجد العتيق، وعملت في الفلاحة والنسيج وحراسة الواحة.',
    ),
    _Era(
      title: 'بناء دار العشيرة',
      period: 'القرن الثاني عشر',
      text:
          'اتفق أعيان العائلات على بناء بيت للاجتماع اسمه "دار العشيرة"، يُحفظ فيه ما يتعلق بالمصالحة، '
          'المواريث، وتنظيم العمل التطوعي (التويزة) مع بقية سكان البلدة.',
    ),
    _Era(
      title: 'نظام الماء والأرض',
      period: 'القرن الرابع عشر',
      text:
          'شاركت العشيرة في تنظيم سد أحباس وقنوات السقي، وأصبح لكل عائلة حق معروف في الماء. '
          'حُفظت هذه الحقوق في وثائق مكتوبة عند العائلات وأمين الصندوق.',
    ),
    _Era(
      title: 'الهجرة والتواصل',
      period: 'القرن العشرون',
      text:
          'انتقل أبناء العشيرة إلى مدن الجزائر وخارجها للعمل والدراسة، فأنشؤوا روابط تعاون. '
          'يحرص اللقاء السنوي في تجنينت على جمع الفروع والأجيال في دار العشيرة.',
    ),
    _Era(
      title: 'الرقمنة والأرشيف',
      period: '2026',
      text:
          'انطلق هذا التطبيق لجمع تاريخ العشيرة، دليل العائلات، وصور المعالم، ورقمنة الوثائق القديمة '
          'قبل أن تتلف، مع حفظها للأجيال القادمة.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'عشيرة المخارجة في تجنينت',
                    style: GoogleFonts.cairo(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.teal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'عشيرة من عشائر بلدة تجنينت (العطف) بوادي مزاب في ولاية غرداية. '
                    'عُرفت بالتعاون في الفلاحة، وبالمحافظة على نظام الماء والأرض، وبحفظ الوثائق العائلية. '
                    'التاريخ المكتوب هنا يعتمد على روايات الأعيان، ويمكن تصحيحه من طرف المجلس.',
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      height: 1.9,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionTitle(
              title: 'محطات تاريخية',
              icon: Icons.timeline_outlined,
            ),
            for (final _Era era in _eras)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              color: AppColors.gold,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Container(
                            width: 2,
                            height: 74,
                            color: AppColors.sandDark,
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    era.title,
                                    style: GoogleFonts.cairo(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.slate,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.goldSoft,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    era.period,
                                    style: GoogleFonts.cairo(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.teal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              era.text,
                              style: GoogleFonts.cairo(
                                fontSize: 12.5,
                                height: 1.85,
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
        ),
      ),
    );
  }
}

class _Era {
  const _Era({
    required this.title,
    required this.period,
    required this.text,
  });

  final String title;
  final String period;
  final String text;
}
