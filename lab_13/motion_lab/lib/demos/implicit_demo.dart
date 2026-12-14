import 'package:flutter/material.dart';
class ImplicitDemo extends StatefulWidget {
  const ImplicitDemo({super.key});
  @override
  State<ImplicitDemo> createState() => _ImplicitDemoState();
}
class _ImplicitDemoState extends State<ImplicitDemo> {
  bool _big = false;
  int _count = 0; 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Implicit animations')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),           // 1.
              curve: Curves.easeInOut,
              width: _big ? 220 : 100,                               // 2.
              height: _big ? 220 : 100,
              decoration: BoxDecoration(
                color: _big ? Colors.teal : Colors.orange,
                borderRadius: BorderRadius.circular(_big ? 48 : 8),
              ),
            ),
            const SizedBox(height: 24),
            AnimatedOpacity(
              opacity: _big ? 1.0 : 0.2,
              duration: const Duration(milliseconds: 400),
              child: const Text('Hello, motion!'),
            ),
            AnimatedPadding(
              duration: const Duration(milliseconds: 500),
              padding: EdgeInsets.all(_big ? 32 : 4),
              child: const Icon(Icons.star, size: 32),
            ),
            SizedBox(
              width: 300,
              height: 48,
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack,
                alignment: _big ? Alignment.centerRight : Alignment.centerLeft,
                child: const Icon(Icons.circle, size: 24),
              ),
            ),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 400),
              style: TextStyle(
                fontSize: _big ? 32 : 16,
                color: _big ? Colors.teal : Colors.grey,
              ),
              child: const Text('Styled'),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: Text('$_count',
                  key: ValueKey(_count),
                  style: const TextStyle(fontSize: 40)),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() {
          _big = !_big;
          _count++;
        }),
        child: const Icon(Icons.play_arrow),
      ),
    );
  }
}