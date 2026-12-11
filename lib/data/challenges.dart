import 'blocks.dart';

/// A block-building exercise: a goal, and a check of the learner's blocks.
class Challenge {
  const Challenge({
    required this.id,
    required this.title,
    required this.goal,
    required this.tip,
    required this.start,
    required this.check,
  });

  final String id;
  final String title;
  final String goal;
  final String tip;

  /// The blocks the learner starts with.
  final List<TriggerBlock> Function() start;

  /// Null when the blocks solve it, otherwise what is missing.
  final String? Function(List<TriggerBlock> blocks) check;
}

Iterable<TriggerBlock> _of(List<TriggerBlock> blocks, TriggerType type) =>
    blocks.where((b) => b.type == type);

bool _says(ActionBlock a, String word) => a.value.toLowerCase().contains(word);

bool _speaks(ActionBlock a) =>
    a.type == ActionType.send || a.type == ActionType.reply;

/// Checks one command trigger of [value] against [test]; the hint names what
/// is missing.
String? _command(
  List<TriggerBlock> blocks,
  String value,
  String missingAction,
  bool Function(TriggerBlock) test,
) {
  final found = _of(
    blocks,
    TriggerType.command,
  ).where((b) => b.value.trim() == value).toList();
  if (found.isEmpty) {
    return 'ต้องมีบล็อก "เมื่อมีคนพิมพ์คำสั่ง" ที่ใส่คำสั่ง $value';
  }
  return found.any(test) ? null : missingAction;
}

/// If/else blocks anywhere under message triggers.
Iterable<ActionBlock> _whens(List<TriggerBlock> blocks) => blocks
    .where((b) => b.type.isMessage)
    .expand((b) => allActions(b.actions))
    .where((a) => a.type == ActionType.when);

String? _ifElse(List<TriggerBlock> blocks, Condition condition) {
  final whens = _whens(blocks).toList();
  if (whens.isEmpty) return 'ต้องมีบล็อก "ถ้า…ไม่งั้น" ใต้เหตุการณ์';
  final right = whens.where((w) => w.condition == condition).toList();
  if (right.isEmpty) {
    return 'เปลี่ยนเงื่อนไขของบล็อก ถ้า…ไม่งั้น เป็น "${condition.label}"';
  }
  if (right.every((w) => w.then.isEmpty)) {
    return 'ช่อง "ให้ทำ" ยังว่าง ใส่บล็อกที่จะทำเมื่อเงื่อนไขเป็นจริง';
  }
  if (right.every((w) => w.otherwise.isEmpty)) {
    return 'ช่อง "ไม่งั้นให้ทำ" ยังว่าง ใส่บล็อกที่จะทำเมื่อเงื่อนไขไม่จริง';
  }
  return null;
}

final challenges = <Challenge>[
  Challenge(
    id: 'ping',
    title: 'ด่าน 1: ตอบ pong',
    goal: 'ให้บอทตอบว่า pong เมื่อมีคนพิมพ์ /ping',
    tip: 'เหตุการณ์ใส่คำสั่งไว้แล้ว ต่อบล็อก "ส่งข้อความ" แล้วแก้ข้อความเป็น pong',
    start: () => [TriggerBlock(TriggerType.command)],
    check: (blocks) => _command(
      blocks,
      '/ping',
      'ต่อบล็อกส่งข้อความหรือตอบกลับที่มีคำว่า pong ไว้ใต้เหตุการณ์',
      (b) => b.actions.any((a) => _speaks(a) && _says(a, 'pong')),
    ),
  ),
  Challenge(
    id: 'greet',
    title: 'ด่าน 2: ทักทายกลับ',
    goal: 'เมื่อมีใครพิมพ์ข้อความที่มีคำว่า สวัสดี ให้บอทตอบกลับคนนั้น',
    tip: 'ใช้เหตุการณ์ "เมื่อข้อความมีคำว่า" แล้วต่อ "ตอบกลับคนส่ง" หรือ "เมนชั่นคนพิมพ์"',
    start: () => [],
    check: (blocks) {
      final found = _of(
        blocks,
        TriggerType.contains,
      ).where((b) => b.value.trim() == 'สวัสดี').toList();
      if (found.isEmpty) {
        return 'ต้องมีบล็อก "เมื่อข้อความมีคำว่า" ที่ใส่คำว่า สวัสดี';
      }
      final replies = found.any(
        (b) => b.actions.any(
          (a) => a.type == ActionType.reply || a.type == ActionType.mention,
        ),
      );
      return replies
          ? null
          : 'ต่อบล็อก "ตอบกลับคนส่ง" หรือ "เมนชั่นคนพิมพ์" ใต้เหตุการณ์';
    },
  ),
  Challenge(
    id: 'two-steps',
    title: 'ด่าน 3: ทำสองอย่างต่อกัน',
    goal:
        'เมื่อพิมพ์ /hello ให้บอทกดอีโมจิที่ข้อความนั้นก่อน แล้วค่อยส่งข้อความ',
    tip: 'บล็อกทำงานจากบนลงล่าง ลำดับสำคัญ ลองลากสลับได้',
    start: () => [],
    check: (blocks) => _command(
      blocks,
      '/hello',
      'ต่อ "กดอีโมจิ" แล้วต่อด้วย "ส่งข้อความ" หรือ "ตอบกลับคนส่ง" ตามลำดับนี้',
      (b) {
        final react = b.actions.indexWhere((a) => a.type == ActionType.react);
        final say = b.actions.indexWhere(_speaks);
        return react >= 0 && say > react;
      },
    ),
  ),
  Challenge(
    id: 'coin',
    title: 'ด่าน 4: โยนเหรียญ',
    goal: 'เมื่อพิมพ์ /coin ให้บอทสุ่มตอบคำใดคำหนึ่งจากอย่างน้อย 2 คำ',
    tip: 'บล็อก "สุ่มคำตอบ" ใส่คำคั่นด้วยเครื่องหมายจุลภาค เช่น หัว,ก้อย',
    start: () => [],
    check: (blocks) => _command(
      blocks,
      '/coin',
      'ต่อบล็อก "สุ่มคำตอบ" ที่มีอย่างน้อย 2 คำคั่นด้วย ,',
      (b) => b.actions.any(
        (a) =>
            a.type == ActionType.random &&
            a.value.split(',').where((w) => w.trim().isNotEmpty).length >= 2,
      ),
    ),
  ),
  Challenge(
    id: 'welcome',
    title: 'ด่าน 5: ต้อนรับสมาชิกใหม่',
    goal: 'เมื่อมีสมาชิกใหม่เข้าเซิร์ฟเวอร์ ให้บอทส่งข้อความต้อนรับ',
    tip: 'ใช้เหตุการณ์ "เมื่อมีสมาชิกใหม่เข้า" ต่อ "ส่งข้อความ" "เมนชั่น" หรือ "การ์ด Embed"',
    start: () => [],
    check: (blocks) {
      final joins = _of(blocks, TriggerType.join).toList();
      if (joins.isEmpty) return 'ต้องมีบล็อก "เมื่อมีสมาชิกใหม่เข้า"';
      const welcome = {
        ActionType.send,
        ActionType.mention,
        ActionType.embed,
        ActionType.dm,
      };
      return joins.any((b) => b.actions.any((a) => welcome.contains(a.type)))
          ? null
          : 'ต่อบล็อกที่ส่งข้อความต้อนรับไว้ใต้เหตุการณ์';
    },
  ),
  Challenge(
    id: 'role',
    title: 'ด่าน 6: ให้ยศอัตโนมัติ',
    goal: 'เมื่อมีสมาชิกใหม่เข้า ให้บอทมอบยศให้ทันที',
    tip: 'บล็อก "ให้ยศ" ต้องใส่ชื่อยศ และบอทต้องมีสิทธิ์จัดการยศในเซิร์ฟเวอร์',
    start: () => [],
    check: (blocks) {
      final joins = _of(blocks, TriggerType.join).toList();
      if (joins.isEmpty) return 'ต้องมีบล็อก "เมื่อมีสมาชิกใหม่เข้า"';
      return joins.any(
            (b) => b.actions.any(
              (a) => a.type == ActionType.role && a.value.trim().isNotEmpty,
            ),
          )
          ? null
          : 'ต่อบล็อก "ให้ยศ" แล้วใส่ชื่อยศ';
    },
  ),
  Challenge(
    id: 'if-else',
    title: 'ด่าน 7: ถ้า…ไม่งั้น',
    goal: 'เมื่อพิมพ์ /vip ถ้าคนพิมพ์มียศ VIP ให้ตอบต้อนรับ ไม่งั้นให้ตอบว่าขอเฉพาะ VIP',
    tip: 'ใช้บล็อก "ถ้า…ไม่งั้น" เลือกเงื่อนไข "คนพิมพ์มียศ" ใส่ชื่อยศ แล้วใส่บล็อกในช่องทั้งสอง',
    start: () => [],
    check: (blocks) {
      final problem = _ifElse(blocks, Condition.hasRole);
      if (problem != null) return problem;
      return _command(
        blocks,
        '/vip',
        'ใส่บล็อก ถ้า…ไม่งั้น ไว้ใต้เหตุการณ์ /vip',
        (b) => allActions(b.actions).any(
          (a) =>
              a.type == ActionType.when &&
              a.condition == Condition.hasRole &&
              a.value.trim().isNotEmpty &&
              a.then.isNotEmpty &&
              a.otherwise.isNotEmpty,
        ),
      );
    },
  ),
  Challenge(
    id: 'admin-only',
    title: 'ด่าน 8: คำสั่งเฉพาะแอดมิน',
    goal: 'เมื่อพิมพ์ /admin ถ้าเป็นแอดมินให้ส่งข้อความทักทาย ไม่งั้นให้ตอบกลับว่าไม่มีสิทธิ์',
    tip: 'ใช้เงื่อนไข "คนพิมพ์เป็นแอดมิน" แล้วใส่บล็อกทั้งช่อง "ให้ทำ" และ "ไม่งั้นให้ทำ"',
    start: () => [],
    check: (blocks) {
      final problem = _ifElse(blocks, Condition.isAdmin);
      if (problem != null) return problem;
      return _command(
        blocks,
        '/admin',
        'ใส่บล็อก ถ้า…ไม่งั้น ไว้ใต้เหตุการณ์ /admin',
        (b) => allActions(b.actions).any(
          (a) =>
              a.type == ActionType.when &&
              a.condition == Condition.isAdmin &&
              a.then.any(_speaks) &&
              a.otherwise.any(_speaks),
        ),
      );
    },
  ),
  Challenge(
    id: 'dice',
    title: 'ด่าน 9: ลูกเต๋า',
    goal: 'เมื่อพิมพ์ /roll ให้บอททอยลูกเต๋า',
    tip: 'สร้างเหตุการณ์คำสั่ง /roll แล้วต่อบล็อก "ทอยลูกเต๋า"',
    start: () => [],
    check: (blocks) => _command(
      blocks,
      '/roll',
      'ต่อบล็อก "ทอยลูกเต๋า" ใต้เหตุการณ์ /roll',
      (b) => allActions(b.actions).any((a) => a.type == ActionType.dice),
    ),
  ),
  Challenge(
    id: 'members',
    title: 'ด่าน 10: นับสมาชิก',
    goal: 'เมื่อพิมพ์ /members ให้บอทบอกจำนวนสมาชิก',
    tip: 'ใช้บล็อก "บอกจำนวนสมาชิก"',
    start: () => [],
    check: (blocks) => _command(
      blocks,
      '/members',
      'ต่อบล็อก "บอกจำนวนสมาชิก" ใต้เหตุการณ์ /members',
      (b) => allActions(b.actions).any((a) => a.type == ActionType.count),
    ),
  ),
  Challenge(
    id: 'thread',
    title: 'ด่าน 11: เปิดเธรด',
    goal: 'เมื่อพิมพ์ /talk ให้บอทสร้างเธรดไว้คุยต่อ',
    tip: 'ใช้บล็อก "สร้างเธรด" และตั้งชื่อเธรด',
    start: () => [],
    check: (blocks) => _command(
      blocks,
      '/talk',
      'ต่อบล็อก "สร้างเธรด" ใต้เหตุการณ์ /talk',
      (b) => allActions(b.actions).any((a) => a.type == ActionType.thread),
    ),
  ),
  Challenge(
    id: 'too-long',
    title: 'ด่าน 12: กันข้อความยาว',
    goal: 'ถ้าข้อความที่มีคำว่า http ยาวเกินกำหนด ให้ลบข้อความ ไม่งั้นกดอีโมจิ',
    tip: 'ใช้เหตุการณ์ "ข้อความมีคำว่า" กับเงื่อนไข "ข้อความยาวเกิน"',
    start: () => [],
    check: (blocks) {
      final problem = _ifElse(blocks, Condition.longerThan);
      if (problem != null) return problem;
      final solved = _whens(blocks).any(
        (w) =>
            w.condition == Condition.longerThan &&
            w.then.any((a) => a.type == ActionType.delete) &&
            w.otherwise.any((a) => a.type == ActionType.react),
      );
      return solved
          ? null
          : 'ช่อง "ให้ทำ" ใส่ลบข้อความ ช่อง "ไม่งั้น" ใส่กดอีโมจิ';
    },
  ),
];
