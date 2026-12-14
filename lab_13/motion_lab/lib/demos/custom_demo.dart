import 'package:flutter/material.dart';
import '../widgets/dots_painter.dart';
import '../widgets/ring_painter.dart';
import '../widgets/wave_painter.dart';

class CustomDemo extends StatefulWidget {
  const CustomDemo({super.key});

  @override
  State<CustomDemo> createState() => _CustomDemoState();
}

class _CustomDemoState extends State<CustomDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Custom animation')),
        body: Column(
          children: [
            Expanded(
              child: CustomPaint(
                painter: WavePainter(_controller, Colors.teal),
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 24),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 0.75),
              duration: const Duration(seconds: 2),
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
            const SizedBox(height: 24),
            SizedBox(
              width: 120,
              height: 40,
              child: CustomPaint(
                painter: DotsPainter(_controller, Colors.teal),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      );
}