import 'package:material_ui/material_ui.dart';

/// Stretch goal 3: staggered animation built using chained implicit onEnd callbacks.
class StaggeredImplicitDemo extends StatefulWidget {
  const StaggeredImplicitDemo({super.key});

  @override
  State<StaggeredImplicitDemo> createState() => _StaggeredImplicitDemoState();
}

class _StaggeredImplicitDemoState extends State<StaggeredImplicitDemo> {
  int _step = 0; // 0 = initial, 1 = opacity, 2 = width, 3 = radius, 4 = color
  bool _forward = true;

  void _toggle() {
    setState(() {
      if (_step == 0) {
        _forward = true;
        _step = 1;
      } else {
        _forward = false;
        _step = 3;
      }
    });
  }

  void _advance(int completedStep) {
    if (!mounted) return;
    if (_forward && _step == completedStep && _step < 4) {
      setState(() => _step++);
    } else if (!_forward && _step == completedStep && _step > 0) {
      setState(() => _step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showOpacity = _step >= 1;
    final wide = _step >= 2;
    final rounded = _step >= 3;
    final orange = _step >= 4;

    return Scaffold(
      appBar: AppBar(title: const Text('Staggered (Implicit onEnd)')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedOpacity(
              opacity: showOpacity ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 450),
              onEnd: () => _advance(1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOut,
                onEnd: () => _advance(_step),
                width: wide ? 200 : 50,
                height: 150,
                decoration: BoxDecoration(
                  color: orange ? Colors.orange : Colors.indigo,
                  borderRadius: BorderRadius.circular(rounded ? 75 : 4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Stage $_step / 4'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggle,
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}
