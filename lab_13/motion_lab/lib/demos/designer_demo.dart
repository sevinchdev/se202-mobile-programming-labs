import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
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

  SMITrigger? _trigger;
  SMIBool? _bool;

  @override
  void dispose() {
    _lottie.dispose();
    super.dispose();
  }

  void _toggleLike() {
    if (_liked) {
      _lottie.reverse();
    } else {
      _lottie.forward(from: 0);
    }
    setState(() => _liked = !_liked);
  }

  void _onRiveInit(Artboard artboard) {
    var controller = StateMachineController.fromArtboard(artboard, 'bumpy');
    if (controller == null && artboard.stateMachines.isNotEmpty) {
      controller = StateMachineController.fromArtboard(
        artboard,
        artboard.stateMachines.first.name,
      );
    }
    if (controller == null) {
      debugPrint('Rive: no state machine found');
      return;
    }
    artboard.addController(controller);

    for (final input in controller.inputs) {
      debugPrint('Rive input: ${input.name} (${input.runtimeType})');
    }
    _trigger = controller.inputs.whereType<SMITrigger>().firstOrNull;
    _bool = controller.inputs.whereType<SMIBool>().firstOrNull;
  }

  void _driveRive() {
    if (_trigger != null) {
      _trigger!.fire();
    } else if (_bool != null) {
      _bool!.value = !_bool!.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lottie and Rive')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Lottie: exported from After Effects as JSON'),
          GestureDetector(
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
          Center(child: Text(_liked ? 'Liked' : 'Tap the heart')),
          const SizedBox(height: 24),
          const Text('Rive: a .riv file with its own state machine'),
          SizedBox(
            height: 240,
            child: RiveAnimation.asset(
              'assets/rive/vehicles.riv',
              fit: BoxFit.contain,
              onInit: _onRiveInit,
            ),
          ),
          FilledButton(
            onPressed: _driveRive,
            child: const Text('Bump (drive Rive input)'),
          ),
        ],
      ),
    );
  }
}