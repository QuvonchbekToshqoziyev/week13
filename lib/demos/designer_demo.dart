import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

class DesignerDemo extends StatefulWidget {
  const DesignerDemo({super.key});

  @override
  State<DesignerDemo> createState() => _DesignerDemoState();
}

class _DesignerDemoState extends State<DesignerDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _lottie = AnimationController(vsync: this);
  bool _liked = false;

  StateMachineController? _riveController;
  SMITrigger? _riveTrigger;
  String _riveState = 'Idle';

  @override
  void dispose() {
    _lottie.dispose();
    _riveController?.dispose();
    super.dispose();
  }

  void _toggleLike() {
    setState(() => _liked = !_liked);
    if (_liked) {
      _lottie.forward();
    } else {
      _lottie.reverse();
    }
  }

  void _onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(
      artboard,
      'State Machine 1',
      onStateChange: (_, stateName) {
        if (mounted) setState(() => _riveState = stateName);
      },
    );
    if (controller != null) {
      artboard.addController(controller);
      _riveController = controller;
      _riveTrigger = controller.findInput<bool>('Trigger 1') as SMITrigger?;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: tap heart to like / unlike (forward / reverse)'),
          const SizedBox(height: 8),
          Center(
            child: GestureDetector(
              onTap: _toggleLike,
              child: Lottie.asset(
                'assets/lottie/heart.json',
                controller: _lottie,
                height: 160,
                onLoaded: (composition) {
                  _lottie.duration = composition.duration;
                },
              ),
            ),
          ),
          Center(
            child: FilledButton(
              onPressed: _toggleLike,
              child: Text(_liked ? 'Unlike (reverse)' : 'Like (forward)'),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Rive: local .riv file with State Machine 1'),
          const SizedBox(height: 8),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/little_machine.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: FilledButton(
              onPressed: () => _riveTrigger?.fire(),
              child: Text('Trigger Rive (state: $_riveState)'),
            ),
          ),
        ],
      ),
    );
  }
}
