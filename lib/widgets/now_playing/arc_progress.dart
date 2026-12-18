import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:musify/main.dart';
import 'package:musify/models/position_data.dart';
import 'package:musify/utilities/formatter.dart';

/// Halbkreis-Fortschrittsbogen (Mockup v7): grosser Radius, Zentrum
/// unter dem Play-Button, Bogen sitzt etwas hoeher. Tippen/Ziehen = Seek.
class ArcProgress extends StatelessWidget {
  const ArcProgress({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PositionData>(
      stream: audioHandler.positionDataStream,
      initialData: audioHandler.currentPositionData,
      builder: (context, snapshot) {
        final data = snapshot.data ??
            PositionData(Duration.zero, Duration.zero, Duration.zero);
        final duration = data.duration.inSeconds;
        final fraction = duration > 0
            ? (data.position.inSeconds / duration).clamp(0.0, 1.0)
            : 0.0;

        void seekAt(Offset local, Size size) {
          if (duration <= 0) return;
          final center = Offset(size.width / 2, size.height + 70);
          var angle = math.atan2(local.dy - center.dy, local.dx - center.dx);
          if (angle < 0) angle += 2 * math.pi;
          // Rechts unterhalb des Zentrums = Bogenende (100%), nicht Anfang.
          if (angle < math.pi / 2) angle += 2 * math.pi;
          final f = ((angle - math.pi * 1.18) / (math.pi * 0.64))
              .clamp(0.0, 1.0);
          audioHandler.seek(Duration(seconds: (f * duration).round()));
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final size = Size(width, width * 0.36);
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => seekAt(d.localPosition, size),
                  onHorizontalDragUpdate: (d) =>
                      seekAt(d.localPosition, size),
                  child: CustomPaint(
                    size: size,
                    painter: _ArcPainter(fraction: fraction),
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formatDuration(data.position.inSeconds),
                      style: const TextStyle(fontSize: 14, color: Colors.white70)),
                  Text(formatDuration(duration),
                      style: const TextStyle(fontSize: 14, color: Colors.white70)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({required this.fraction});

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height + 70);
    final radius = size.width * 0.58;
    final rect = Rect.fromCircle(center: center, radius: radius);
    // Sichtbarer Bogen: von links oben nach rechts oben, Zentrum darunter.
    const start = math.pi * 1.18;
    const sweep = math.pi * 0.64;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x40FFFFFF);
    canvas.drawArc(rect, start, sweep, false, track);

    final progress = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF02CD41);
    canvas.drawArc(rect, start, sweep * fraction, false, progress);

    // Moving dot at the current playback position.
    final angle = start + sweep * fraction;
    final dotCenter = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    canvas.drawCircle(
      dotCenter,
      13,
      Paint()..color = const Color(0xFF02CD41),
    );
    canvas.drawCircle(dotCenter, 6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) =>
      oldDelegate.fraction != fraction;
}
