import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/avatars.dart';
import '../data/shop.dart';
import '../state/progress.dart';
import '../state/raffle.dart';
import '../state/stats.dart';
import '../data/lang.dart';
import '../theme.dart';
import '../widgets/avatar_frame.dart';
import '../widgets/smooth_page_route.dart';
import 'raffle_page.dart';

/// Spend coins (one per XP earned) on profile decorations. Tapping an item
/// tries it on before buying.
class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  final Map<ShopKind, ShopItem> _trying = {};

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'ร้านค้า', 'Shop')),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(
                  Icons.monetization_on_rounded,
                  color: AppColors.yellow,
                ),
                const SizedBox(width: 6),
                Text(
                  tr(
                    context,
                    'เหรียญ ${progress.coins}',
                    'Coins ${progress.coins}',
                  ),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: _tryOn(progress),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.redeem_rounded,
                      color: AppColors.accent,
                    ),
                    title: Text(tr(context, 'วงล้อชิงรางวัล', 'Prize wheel')),
                    subtitle: Text(
                      tr(
                        context,
                        'ใช้เหรียญซื้อสิทธิ์ แล้วลุ้นรางวัล',
                        'Buy a ticket with coins',
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _openRaffle,
                  ),
                ),
                Text(
                  tr(
                    context,
                    'แตะของเพื่อลองใส่ ได้ 1 เหรียญทุกครั้งที่ได้ XP การซื้อไม่ทำให้อันดับลดลง',
                    'Tap an item to try it. You earn a coin per XP; buying never lowers your rank',
                  ),
                  style: TextStyle(color: context.colors.muted, fontSize: 12),
                ),
                for (final kind in ShopKind.values) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 18, bottom: 10),
                    child: Text(
                      '${kind.label}  ${shopItems.where((i) => i.kind == kind && progress.owns(i.id)).length}/${shopItems.where((i) => i.kind == kind).length}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  LayoutBuilder(
                    builder: (context, box) => Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final item
                            in shopItems.where((i) => i.kind == kind).toList()
                              ..sort((a, b) => a.price - b.price))
                          SizedBox(
                            width: (box.maxWidth - 10) / 2,
                            child: _tile(progress, item),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openRaffle() async {
    final user = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              'เข้าสู่ระบบก่อนจึงร่วมชิงโชคได้',
              'Sign in to join the draw',
            ),
          ),
        ),
      );
      return;
    }
    final navigator = Navigator.of(context);
    final admin = await isAdmin(user.uid);
    navigator.push(
      SmoothPageRoute(
        RafflePage(
          store: FirestoreRaffle(),
          uid: user.uid,
          name: user.displayName ?? user.email?.split('@').first ?? 'ผู้เรียน',
          admin: admin,
        ),
      ),
    );
  }

  /// The profile card as it would look with the items being tried.
  Widget _tryOn(LearnerProgress progress) {
    final frame = _trying[ShopKind.frame] ?? progress.equipped(ShopKind.frame);
    final card = _trying[ShopKind.card] ?? progress.equipped(ShopKind.card);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: card == null
            ? AppColors.brand
            : LinearGradient(colors: card.colors),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          AvatarFrame(
            frame: frame,
            child: CircleAvatar(
              radius: 26,
              backgroundColor: Colors.white,
              child: Text(
                avatarEmoji(progress.avatar) ?? '🤖',
                style: const TextStyle(fontSize: 26),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'ตัวอย่างโปรไฟล์\nเลเวล ${progress.level} · ${levelTitle(progress.level)}',
              style: const TextStyle(color: Colors.white),
            ),
          ),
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
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(colors: item.colors),
          ),
        );

  Widget _tile(LearnerProgress progress, ShopItem item) {
    final owned = progress.owns(item.id);
    final on = progress.equipped(item.kind)?.id == item.id;
    final canBuy = progress.coins >= item.price;
    final muted = TextStyle(color: context.colors.muted, fontSize: 12);
    return GestureDetector(
      onTap: () => setState(() => _trying[item.kind] = item),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: cardDecoration(
          context,
          border: on
              ? AppColors.green
              : _trying[item.kind] == item
              ? AppColors.accent
              : null,
        ),
        child: Column(
          children: [
            SizedBox(height: 60, child: Center(child: _preview(item))),
            const SizedBox(height: 8),
            Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(rarity(item), style: muted),
            Text(
              owned
                  ? (on
                        ? tr(context, 'กำลังใช้', 'In use')
                        : tr(context, 'เป็นของคุณแล้ว', 'Owned'))
                  : tr(context, '${item.price} เหรียญ', '${item.price} coins'),
              style: muted,
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: !owned
                  ? FilledButton(
                      onPressed: canBuy ? () => _buy(progress, item) : null,
                      child: Text(
                        canBuy
                            ? tr(context, 'ซื้อ', 'Buy')
                            : tr(context, 'ไม่พอ', 'Too few'),
                      ),
                    )
                  : on
                  ? OutlinedButton(
                      onPressed: () {
                        _trying.remove(item.kind);
                        progress.unequip(item.kind);
                      },
                      child: Text(tr(context, 'ถอด', 'Remove')),
                    )
                  : FilledButton.tonal(
                      onPressed: () {
                        _trying.remove(item.kind);
                        progress.equip(item);
                      },
                      child: Text(tr(context, 'ใช้', 'Use')),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _buy(LearnerProgress progress, ShopItem item) {
    _trying.remove(item.kind);
    progress.buy(item);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('ซื้อ ${item.name} แล้ว และใส่ให้เลย')),
    );
  }
}
