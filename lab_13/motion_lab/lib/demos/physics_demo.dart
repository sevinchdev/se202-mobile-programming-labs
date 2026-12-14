import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class PhysicsDemo extends StatefulWidget {
  const PhysicsDemo({super.key});

  @override
  State<PhysicsDemo> createState() => _PhysicsDemoState();
}

class _PhysicsDemoState extends State<PhysicsDemo>
    with TickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController.unbounded(vsync: this); // 9.
  late final AnimationController _dropController =
      AnimationController(vsync: this);

  Alignment _dragAlignment = Alignment.center;
  Animation<Alignment> _animation = const AlwaysStoppedAnimation(Alignment.center);
  bool _bounced = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() => _dragAlignment = _animation.value));
    _dropController.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_bounced) {
        _bounced = true; // only the first landing triggers the bounce
        const spring = SpringDescription(mass: 1, stiffness: 300, damping: 10);
        _dropController.animateWith(SpringSimulation(spring, 1, 1, -3));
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
    _animation =
        _controller.drive(AlignmentTween(begin: _dragAlignment, end: Alignment.center));
    final velocity = Offset(
            pixelsPerSecond.dx / size.width, pixelsPerSecond.dy / size.height)
        .distance;
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 12); // 10.
    _controller.animateWith(SpringSimulation(spring, 0, 1, -velocity)); // 11.
  }

  void _drop() {
    _bounced = false;
    _dropController.value = 0;
    _dropController.animateWith(GravitySimulation(2.0, 0, 1, 0));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Physics: spring')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxHeight;
          return Stack(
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
              AnimatedBuilder(
                animation: _dropController,
                builder: (context, _) => Positioned(
                  left: 24,
                  top: _dropController.value * (h - 40),
                  child: const CircleAvatar(
                      radius: 20, backgroundColor: Colors.orange),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(onPressed: _drop, child: const Text('Drop')),
        ),
      ),
    );
  }
}