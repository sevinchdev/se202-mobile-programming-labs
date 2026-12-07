import 'dart:math' as math;
import 'package:flutter/material.dart';

class TweenDemo extends StatefulWidget {
  const TweenDemo({super.key});

  @override
  State<TweenDemo> createState() => _TweenDemoState();
}

class _TweenDemoState extends State<TweenDemo> {
  double _target = 0;
  Curve _curve = Curves.linear;

  void _run(Curve curve) => setState(() {
        _curve = curve;
        _target = _target == 0 ? 1 : 0;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tween animation')),
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Colour track: grey -> teal, drawn first so it sits behind the logo
            TweenAnimationBuilder<Color?>(
              tween: ColorTween(
                begin: Colors.grey,
                end: _target == 0 ? Colors.grey : Colors.teal,
              ),
              duration: const Duration(seconds: 1),
              builder: (context, color, _) => Container(
                width: 280,
                height: 110,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(55),
                ),
              ),
            ),
            // Logo: slides and rotates, shaped by the chosen curve
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: _target), // 4.
              duration: const Duration(seconds: 1),
              curve: _curve, // 5.
              builder: (context, value, child) => Transform.translate(
                offset: Offset(value * 160 - 80, 0),
                child: Transform.rotate(
                  angle: value * 2 * math.pi,
                  child: child,
                ),
              ),
              child: const FlutterLogo(size: 80), // 6.
            ),
          ],
        ),
      ),
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButton<Curve>(
            value: _curve,
            items: const <DropdownMenuItem<Curve>>[
              DropdownMenuItem(value: Curves.linear, child: Text('linear')),
              DropdownMenuItem(value: Curves.easeIn, child: Text('easeIn')),
              DropdownMenuItem(
                  value: Curves.easeOutCubic, child: Text('easeOutCubic')),
              DropdownMenuItem(
                  value: Curves.elasticOut, child: Text('elasticOut')),
              DropdownMenuItem(
                  value: Curves.bounceOut, child: Text('bounceOut')),
            ],
            onChanged: (c) => setState(() => _curve = c!),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => _run(_curve),
            child: const Text('Play'),
          ),
        ],
      ),
    );
  }
}