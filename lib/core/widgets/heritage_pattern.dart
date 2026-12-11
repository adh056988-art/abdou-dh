import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// شريط زخرفي هندسي مستوحى من نقوش وادي مزاب.
class HeritagePattern extends StatelessWidget {
  const HeritagePattern({super.key, this.height = 12});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _PatternPainter()),
    );
  }
}

class _PatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint background = Paint()..color = AppColors.sandDark;
    canvas.drawRect(Offset.zero & size, background);

    final Paint teal = Paint()..color = AppColors.teal;
    final Paint gold = Paint()..color = AppColors.gold;

    const double step = 20;
    double x = 0;
    int index = 0;

    while (x < size.width) {
      final Path triangle = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + step / 2, 0)
        ..lineTo(x + step, size.height)
        ..close();
      canvas.drawPath(triangle, index.isEven ? teal : gold);
      x += step;
      index++;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
