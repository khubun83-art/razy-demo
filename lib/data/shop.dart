import 'package:flutter/material.dart';

enum ShopKind {
  frame('กรอบรูปโปรไฟล์'),
  card('สีการ์ดโปรไฟล์');

  const ShopKind(this.label);

  final String label;
}

/// Something coins can buy. [colors] draws the frame ring or the card gradient.
class ShopItem {
  const ShopItem(this.id, this.kind, this.name, this.price, this.colors);

  final String id;
  final ShopKind kind;
  final String name;
  final int price;
  final List<Color> colors;
}

const shopItems = <ShopItem>[
  ShopItem('frame-gold', ShopKind.frame, 'กรอบทอง', 40, [
    Color(0xFFFFD54F),
    Color(0xFFFF9800),
  ]),
  ShopItem('frame-neon', ShopKind.frame, 'กรอบนีออน', 80, [
    Color(0xFF00E5FF),
    Color(0xFF2979FF),
  ]),
  ShopItem('frame-sakura', ShopKind.frame, 'กรอบซากุระ', 120, [
    Color(0xFFFF80AB),
    Color(0xFFE040FB),
  ]),
  ShopItem('frame-rainbow', ShopKind.frame, 'กรอบสายรุ้ง', 250, [
    Color(0xFFFF5252),
    Color(0xFFFFEB3B),
    Color(0xFF69F0AE),
    Color(0xFF40C4FF),
    Color(0xFFE040FB),
  ]),
  ShopItem('card-sunset', ShopKind.card, 'การ์ดพระอาทิตย์ตก', 60, [
    Color(0xFFFF7043),
    Color(0xFFD81B60),
  ]),
  ShopItem('card-forest', ShopKind.card, 'การ์ดป่าเขียว', 100, [
    Color(0xFF00897B),
    Color(0xFF1B5E20),
  ]),
  ShopItem('card-galaxy', ShopKind.card, 'การ์ดกาแล็กซี', 200, [
    Color(0xFF311B92),
    Color(0xFF000000),
    Color(0xFF6A1B9A),
  ]),
];

ShopItem? shopItem(String? id) {
  for (final item in shopItems) {
    if (item.id == id) return item;
  }
  return null;
}

/// A title that grows with the learner's level.
String levelTitle(int level) {
  if (level >= 15) return 'ปรมาจารย์บอท';
  if (level >= 8) return 'ผู้เชี่ยวชาญ';
  if (level >= 5) return 'ช่างบอท';
  if (level >= 3) return 'นักสร้างบอท';
  return 'มือใหม่';
}
