import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

class OnboardingDemo extends StatefulWidget {
  const OnboardingDemo({super.key});

  @override
  State<OnboardingDemo> createState() => _OnboardingDemoState();
}

class _OnboardingDemoState extends State<OnboardingDemo> {
  static const _titles = ['Welcome', 'Move around', 'All set'];
  static const _icons = [Icons.waving_hand, Icons.swipe, Icons.check_circle];

  int _step = 0;
  bool _reverse = false;

  void _go(int delta) => setState(() {
        _reverse = delta < 0; // Back plays the animation the other way
        _step += delta;
      });

  Future<void> _openDialog() {
    return showModal<void>(
      context: context,
      configuration: const FadeScaleTransitionConfiguration(),
      builder: (context) => AlertDialog(
        title: const Text('Fade scale dialog'),
        content: const Text('It grows out of the centre and fades in.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final last = _step == _titles.length - 1;
    return Scaffold(
      appBar: AppBar(title: const Text('Shared axis and fade scale')),
      body: Column(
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
              child: Center(
                key: ValueKey(_step),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_icons[_step], size: 96),
                    const SizedBox(height: 16),
                    Text('Step ${_step + 1} of 3: ${_titles[_step]}',
                        style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
              ),
            ),
          ),
          TextButton(
              onPressed: _openDialog, child: const Text('Open dialog')),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: _step == 0 ? null : () => _go(-1),
                  child: const Text('Back'),
                ),
                FilledButton(
                  onPressed: last ? () => Navigator.of(context).pop() : () => _go(1),
                  child: Text(last ? 'Done' : 'Next'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}