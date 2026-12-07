import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  double _target = 0;
  Curve _curve = Curves.linear;

  static const _curves = <String, Curve>{
    'linear': Curves.linear,
    'easeIn': Curves.easeIn,
    'easeOutCubic': Curves.easeOutCubic,
    'elasticOut': Curves.elasticOut,
    'bounceOut': Curves.bounceOut,
  };

  void _run(Curve curve) => setState(() {
        _curve = curve;
        _target = _target == 0 ? 1 : 0;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<Color?>(
              tween: ColorTween(
                begin: Colors.grey.shade300,
                end: _target == 0 ? Colors.grey.shade300 : Colors.teal,
              ),
              duration: const Duration(seconds: 1),
              curve: _curve,
              builder: (context, bgColor, child) => Container(
                width: 260,
                height: 140,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: child,
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: _target),
                duration: const Duration(seconds: 1),
                curve: _curve,
                builder: (context, value, child) => Transform.translate(
                  offset: Offset(value * 160 - 80, 0),
                  child: Transform.rotate(
                    angle: value * 2 * math.pi,
                    child: child,
                  ),
                ),
                child: const FlutterLogo(size: 80),
              ),
            ),
            const SizedBox(height: 24),
            DropdownButton<Curve>(
              value: _curve,
              items: [
                for (final entry in _curves.entries)
                  DropdownMenuItem(
                    value: entry.value,
                    child: Text(entry.key),
                  ),
              ],
              onChanged: (c) {
                if (c != null) _run(c);
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _run(_curve),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
