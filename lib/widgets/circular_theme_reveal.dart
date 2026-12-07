import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Stretch goal 2: circular theme reveal from the tapped point using ClipPath
/// and an explicit AnimationController.
class CircularThemeReveal extends StatefulWidget {
  const CircularThemeReveal({
    super.key,
    required this.isDark,
    required this.child,
  });

  final bool isDark;
  final Widget child;

  static CircularThemeRevealState? of(BuildContext context) =>
      context.findAncestorStateOfType<CircularThemeRevealState>();

  @override
  State<CircularThemeReveal> createState() => CircularThemeRevealState();
}

class CircularThemeRevealState extends State<CircularThemeReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  Offset _origin = Offset.zero;
  VoidCallback? _onToggleTheme;

  void toggleAt(Offset globalCenter, VoidCallback applyTheme) {
    _origin = globalCenter;
    _onToggleTheme = applyTheme;
    applyTheme();
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (!_controller.isAnimating || _onToggleTheme == null) {
          return child!;
        }
        return ClipPath(
          clipper: _CircleRevealClipper(
            origin: _origin,
            progress: Curves.easeInOut.transform(_controller.value),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _CircleRevealClipper extends CustomClipper<Path> {
  const _CircleRevealClipper({required this.origin, required this.progress});

  final Offset origin;
  final double progress;

  @override
  Path getClip(Size size) {
    final dx = math.max(origin.dx, size.width - origin.dx);
    final dy = math.max(origin.dy, size.height - origin.dy);
    final maxRadius = math.sqrt(dx * dx + dy * dy);
    return Path()
      ..addOval(Rect.fromCircle(center: origin, radius: maxRadius * progress));
  }

  @override
  bool shouldReclip(_CircleRevealClipper oldClipper) =>
      oldClipper.progress != progress || oldClipper.origin != origin;
}
