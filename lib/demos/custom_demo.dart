import 'package:material_ui/material_ui.dart';

import '../widgets/loading_dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  double _ringTarget = 0.75;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom animation')),
      body: Column(
        children: [
          const SizedBox(height: 24),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _ringTarget),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => SizedBox(
              width: 140,
              height: 140,
              child: CustomPaint(
                painter: RingPainter(value),
                child: Center(
                  child: Text(
                    '${(value * 100).round()}%',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: () => setState(
              () => _ringTarget = _ringTarget == 0.75 ? 0.25 : 0.75,
            ),
            child: const Text('Toggle ring (25% / 75%)'),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 180,
            height: 48,
            child: CustomPaint(
              painter: LoadingDotsPainter(_controller, Colors.teal),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: WavePainter(_controller, Colors.teal),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
