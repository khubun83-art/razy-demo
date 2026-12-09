import 'package:flutter/material.dart';

import '../data/shop.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/avatar_frame.dart';

/// Spend coins (one per XP earned) on profile decorations.
class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('ร้านค้า')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: cardDecoration(context),
            child: Row(
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: AppColors.yellow,
                  size: 36,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'เหรียญ ${progress.coins}',
                        style: const TextStyle(fontSize: 20),
                      ),
                      Text(
                        'ได้ 1 เหรียญทุกครั้งที่ได้ XP การซื้อไม่ทำให้ XP หรืออันดับลดลง',
                        style: TextStyle(
                          color: context.colors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          for (final kind in ShopKind.values) ...[
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 8),
              child: Text(kind.label, style: const TextStyle(fontSize: 17)),
            ),
            for (final item in shopItems.where((i) => i.kind == kind))
              _row(context, progress, item),
          ],
        ],
      ),
    );
  }

  Widget _preview(ShopItem item) => item.kind == ShopKind.frame
      ? AvatarFrame(
          frame: item,
          child: const CircleAvatar(
            radius: 24,
            backgroundColor: Colors.white,
            child: Text('🤖', style: TextStyle(fontSize: 24)),
          ),
        )
      : Container(
          width: 56,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(colors: item.colors),
          ),
        );

  Widget _row(BuildContext context, LearnerProgress progress, ShopItem item) {
    final owned = progress.owns(item.id);
    final on = progress.equipped(item.kind)?.id == item.id;
    final canBuy = progress.coins >= item.price;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: cardDecoration(context, border: on ? AppColors.green : null),
      child: Row(
        children: [
          SizedBox(width: 64, child: Center(child: _preview(item))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name),
                Text(
                  owned
                      ? (on ? 'กำลังใช้' : 'เป็นของคุณแล้ว')
                      : '${item.price} เหรียญ',
                  style: TextStyle(color: context.colors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          if (!owned)
            FilledButton(
              onPressed: canBuy
                  ? () {
                      progress.buy(item);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('ซื้อ ${item.name} แล้ว และใส่ให้เลย'),
                        ),
                      );
                    }
                  : null,
              child: Text(canBuy ? 'ซื้อ' : 'ไม่พอ'),
            )
          else if (on)
            OutlinedButton(
              onPressed: () => progress.unequip(item.kind),
              child: const Text('ถอด'),
            )
          else
            FilledButton.tonal(
              onPressed: () => progress.equip(item),
              child: const Text('ใช้'),
            ),
        ],
      ),
    );
  }
}
