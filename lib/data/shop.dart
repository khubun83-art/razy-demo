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
  ShopItem('frame-leaf', ShopKind.frame, 'กรอบใบไม้', 60, [
    Color(0xFFA5D6A7),
    Color(0xFF2E7D32),
  ]),
  ShopItem('frame-ice', ShopKind.frame, 'กรอบน้ำแข็ง', 100, [
    Color(0xFFE1F5FE),
    Color(0xFF4FC3F7),
  ]),
  ShopItem('frame-fire', ShopKind.frame, 'กรอบเปลวไฟ', 180, [
    Color(0xFFFFEB3B),
    Color(0xFFFF5722),
    Color(0xFFB71C1C),
  ]),
  ShopItem('frame-royal', ShopKind.frame, 'กรอบราชา', 400, [
    Color(0xFFFFF8E1),
    Color(0xFFFFC107),
    Color(0xFF8D6E63),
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
  ShopItem('card-ocean', ShopKind.card, 'การ์ดทะเลลึก', 80, [
    Color(0xFF0277BD),
    Color(0xFF002F6C),
  ]),
  ShopItem('card-sakura', ShopKind.card, 'การ์ดซากุระ', 150, [
    Color(0xFFC2185B),
    Color(0xFF7B1F4B),
  ]),
  ShopItem('card-ember', ShopKind.card, 'การ์ดถ่านแดง', 320, [
    Color(0xFF3E2723),
    Color(0xFFBF360C),
  ]),
];

ShopItem? shopItem(String? id) {
  for (final item in shopItems) {
    if (item.id == id) return item;
  }
  return null;
}

/// How special an item is, judged by its price.
String rarity(ShopItem item) => item.price >= 200
    ? 'ตำนาน'
    : item.price >= 100
    ? 'หายาก'
    : 'ธรรมดา';

/// A title that grows with the learner's level.
String levelTitle(int level) {
  if (level >= 15) return 'ปรมาจารย์บอท';
  if (level >= 8) return 'ผู้เชี่ยวชาญ';
  if (level >= 5) return 'ช่างบอท';
  if (level >= 3) return 'นักสร้างบอท';
  return 'มือใหม่';
}
