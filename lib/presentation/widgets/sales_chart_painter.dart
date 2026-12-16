import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/pos_theme.dart';

class WeeklySalesBarChart extends StatelessWidget {
  final List<double> dailyTotals;
  final List<String> labels;

  const WeeklySalesBarChart({
    super.key,
    required this.dailyTotals,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(double.infinity, 165),
      painter: _SalesBarPainter(dailyTotals: dailyTotals, labels: labels),
    );
  }
}

class _SalesBarPainter extends CustomPainter {
  final List<double> dailyTotals;
  final List<String> labels;

  _SalesBarPainter({required this.dailyTotals, required this.labels});

  @override
  void paint(Canvas canvas, Size size) {
    if (dailyTotals.isEmpty) return;

    final maxVal = max(dailyTotals.reduce(max), 1.0);
    const bottomSpace = 24.0;
    const topSpace = 12.0;
    final chartHeight = size.height - bottomSpace - topSpace;
    final slotWidth = size.width / dailyTotals.length;
    final barWidth = min(slotWidth * 0.46, 30.0);

    final gridPaint = Paint()
      ..color = PosTheme.border
      ..strokeWidth = 1;
    for (int i = 0; i <= 2; i++) {
      final y = topSpace + (chartHeight / 2) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    for (int i = 0; i < dailyTotals.length; i++) {
      final ratio = dailyTotals[i] / maxVal;
      final barHeight = max(ratio * chartHeight, 6.0);
      final centerX = (i * slotWidth) + (slotWidth / 2);
      final left = centerX - (barWidth / 2);
      final top = topSpace + (chartHeight - barHeight);

      final isToday = i == dailyTotals.length - 1;
      final barPaint = Paint()
        ..color = isToday
            ? PosTheme.indigo
            : PosTheme.indigo.withValues(alpha: 0.28);

      final rrect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
      );
      canvas.drawRRect(rrect, barPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
            color: isToday ? PosTheme.slateDark : Colors.grey.shade600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(centerX - (tp.width / 2), size.height - bottomSpace + 6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SalesBarPainter oldDelegate) =>
      oldDelegate.dailyTotals != dailyTotals;
}
