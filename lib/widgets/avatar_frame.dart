import 'package:flutter/material.dart';

import '../data/shop.dart';

/// A coloured ring around an avatar, if the learner bought and chose a frame.
class AvatarFrame extends StatelessWidget {
  const AvatarFrame({super.key, required this.frame, required this.child});

  final ShopItem? frame;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final item = frame;
    if (item == null) return child;
    return Container(
      key: const ValueKey('avatar-frame'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(colors: [...item.colors, item.colors.first]),
        boxShadow: [
          BoxShadow(
            color: item.colors.first.withValues(alpha: .6),
            blurRadius: 10,
          ),
        ],
      ),
      child: child,
    );
  }
}
