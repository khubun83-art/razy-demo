import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Shakes its child sideways each time [shakes] goes up, if [enabled] and the
/// phone does not ask for less motion.
class ShakeBox extends StatefulWidget {
  const ShakeBox({
    super.key,
    required this.shakes,
    required this.enabled,
    required this.child,
  });

  final int shakes;
  final bool enabled;
  final Widget child;

  @override
  State<ShakeBox> createState() => _ShakeBoxState();
}

class _ShakeBoxState extends State<ShakeBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(ShakeBox old) {
    super.didUpdateWidget(old);
    if (widget.shakes > old.shakes &&
        widget.enabled &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final t = _controller.value;
      // Four quick swings that fade out.
      final x = t == 0 || t == 1
          ? 0.0
          : math.sin(t * math.pi * 8) * 10 * (1 - t);
      return Transform.translate(offset: Offset(x, 0), child: child);
    },
  );
}
