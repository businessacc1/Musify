import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:musify/theme/app_typography.dart';

/// Spline chart of listening minutes per month (Catmull-Rom -> Bezier).
class ListeningSplineChart extends StatelessWidget {
  const ListeningSplineChart({super.key, required this.monthlyMinutes});

  /// Minutes per month, oldest first.
  final List<({String label, int minutes})> monthlyMinutes;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 160,
          width: double.infinity,
          child: CustomPaint(
            painter: _SplinePainter(
              values: monthlyMinutes.map((m) => m.minutes.toDouble()).toList(),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final m in monthlyMinutes)
              Expanded(
                child: Text(
                  m.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppType.sizeMicro,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _SplinePainter extends CustomPainter {
  const _SplinePainter({required this.values});

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final maxValue = math.max(values.reduce(math.max), 1.0);
    const padTop = 14.0;
    const padBottom = 8.0;
    final chartHeight = size.height - padTop - padBottom;
    final stepX = size.width / (values.length - 1);

    Offset point(int i) => Offset(
          i * stepX,
          padTop + chartHeight * (1 - values[i] / maxValue),
        );
    final points = [for (var i = 0; i < values.length; i++) point(i)];

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[math.max(i - 1, 0)];
      final p1 = points[i];
      final p2 = points[i + 1];
      final p3 = points[math.min(i + 2, points.length - 1)];
      path.cubicTo(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
        p2.dx,
        p2.dy,
      );
    }

    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()..color = const Color(0x3302CD41),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF02CD41),
    );
    for (final p in points) {
      canvas.drawCircle(p, 4, Paint()..color = const Color(0xFF02CD41));
      canvas.drawCircle(p, 2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_SplinePainter oldDelegate) =>
      oldDelegate.values != values;
}
