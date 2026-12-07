import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class LoadingDotsPainter extends CustomPainter {
  LoadingDotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final cy = size.height / 2;
    final spacing = size.width / 4;
    for (var i = 0; i < 3; i++) {
      final wave = math.sin((progress.value + i / 3) * 2 * math.pi);
      final radius = 8.0 + 6.0 * (0.5 + 0.5 * wave);
      final cx = spacing * (i + 1);
      canvas.drawCircle(Offset(cx, cy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(LoadingDotsPainter oldDelegate) =>
      oldDelegate.color != color;
}
