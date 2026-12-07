import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';

class PrecannedDemo extends StatefulWidget {
  const PrecannedDemo({super.key});

  @override
  State<PrecannedDemo> createState() => _PrecannedDemoState();
}

class _PrecannedDemoState extends State<PrecannedDemo> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pre-canned (Material motion)')),
      body: PageTransitionSwitcher(
        transitionBuilder: (child, primary, secondary) => FadeThroughTransition(
          animation: primary,
          secondaryAnimation: secondary,
          child: child,
        ),
        child: switch (_tab) {
          0 => const Inbox(key: ValueKey('inbox')),
          1 => const Starred(key: ValueKey('starred')),
          _ => const OnboardingFlow(key: ValueKey('onboarding')),
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.star), label: 'Starred'),
          NavigationDestination(icon: Icon(Icons.explore), label: 'Onboarding'),
        ],
      ),
    );
  }
}

class Inbox extends StatelessWidget {
  const Inbox({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        children: [
          for (var i = 1; i <= 5; i++)
            OpenContainer(
              closedBuilder: (context, open) => ListTile(
                title: Text('Message $i'),
                onTap: open,
              ),
              openBuilder: (context, close) => Scaffold(
                appBar: AppBar(title: Text('Message $i')),
                body: const Center(child: Text('The tile grew into this page.')),
              ),
            ),
        ],
      );
}

class Starred extends StatelessWidget {
  const Starred({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No starred messages'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => showModal<void>(
                context: context,
                configuration: const FadeScaleTransitionConfiguration(),
                builder: (context) => AlertDialog(
                  title: const Text('FadeScale dialog'),
                  content: const Text(
                    'Opened with showModal and FadeScaleTransitionConfiguration.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ),
              child: const Text('Open FadeScale modal'),
            ),
          ],
        ),
      );
}

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _step = 0;
  bool _reverse = false;

  static const _steps = [
    ('Step 1 · Welcome', 'Swipe or press Next to move forward along the horizontal axis.'),
    ('Step 2 · Transitions', 'SharedAxisTransition communicates spatial order between steps.'),
    ('Step 3 · Ready', 'Tap Back to reverse along the same horizontal axis, or open a modal.'),
  ];

  void _go(int next) {
    setState(() {
      _reverse = next < _step;
      _step = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final (title, body) = _steps[_step];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Expanded(
            child: PageTransitionSwitcher(
              reverse: _reverse,
              transitionBuilder: (child, primary, secondary) =>
                  SharedAxisTransition(
                animation: primary,
                secondaryAnimation: secondary,
                transitionType: SharedAxisTransitionType.horizontal,
                child: child,
              ),
              child: Card(
                key: ValueKey(_step),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 12),
                        Text(body, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(
                onPressed: _step > 0 ? () => _go(_step - 1) : null,
                child: const Text('Back'),
              ),
              Text('${_step + 1} / ${_steps.length}'),
              FilledButton(
                onPressed: _step < _steps.length - 1 ? () => _go(_step + 1) : null,
                child: const Text('Next'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
