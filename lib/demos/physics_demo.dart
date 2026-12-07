import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController.unbounded(vsync: this);
  late final AnimationController _dropController =
      AnimationController(vsync: this);

  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation =
      const AlwaysStoppedAnimation(Alignment.center);
  bool _bouncing = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() => _dragAlignment = _animation.value);
    });
    _dropController.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_bouncing) {
        _bouncing = true;
        _dropController.animateWith(
          SpringSimulation(
            const SpringDescription(mass: 1, stiffness: 300, damping: 8),
            1.0,
            1.0,
            -4.0,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _dropController.dispose();
    super.dispose();
  }

  void _runSpring(Offset pixelsPerSecond, Size size) {
    final unitVelocity = Offset(
      pixelsPerSecond.dx / size.width,
      pixelsPerSecond.dy / size.height,
    );
    final speed = pixelsPerSecond.distance;

    // Stretch goal 1: fast fling dismisses with FrictionSimulation
    if (speed > 1200) {
      final dir = unitVelocity / unitVelocity.distance;
      final end = _dragAlignment + Alignment(dir.dx * 3.0, dir.dy * 3.0);
      _animation =
          _controller.drive(AlignmentTween(begin: _dragAlignment, end: end));
      _controller.animateWith(FrictionSimulation(0.15, 0, unitVelocity.distance / 3.0));
      return;
    }

    _animation = _controller
        .drive(AlignmentTween(begin: _dragAlignment, end: Alignment.center));
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12);
    _controller.animateWith(
      SpringSimulation(spring, 0, 1, -unitVelocity.distance),
    );
  }

  void _dropBall() {
    _bouncing = false;
    _dropController.value = 0;
    _dropController.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  void _resetCard() {
    _controller.stop();
    setState(() {
      _dragAlignment = Alignment.center;
      _animation = const AlwaysStoppedAnimation(Alignment.center);
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Physics: spring & gravity'),
        actions: [
          TextButton(onPressed: _resetCard, child: const Text('Reset')),
          FilledButton(onPressed: _dropBall, child: const Text('Drop')),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          GestureDetector(
            onPanDown: (_) => _controller.stop(),
            onPanUpdate: (details) => setState(() {
              _dragAlignment += Alignment(
                details.delta.dx / (size.width / 2),
                details.delta.dy / (size.height / 2),
              );
            }),
            onPanEnd: (details) =>
                _runSpring(details.velocity.pixelsPerSecond, size),
            child: Align(
              alignment: _dragAlignment,
              child: const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: FlutterLogo(size: 96),
                ),
              ),
            ),
          ),
          Positioned(
            right: 24,
            top: 24,
            bottom: 24,
            width: 40,
            child: AnimatedBuilder(
              animation: _dropController,
              builder: (context, _) => Align(
                alignment: Alignment(0, _dropController.value * 2 - 1),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Colors.teal,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
