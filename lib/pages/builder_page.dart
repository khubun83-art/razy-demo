import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/lang.dart';
import '../data/en_ui.dart';
import '../data/blocks.dart';
import '../state/bot_picture.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'bot_lab_page.dart';
import 'run_page.dart';

const _maxDepth = 2;
const _triggerColor = Color(0xFFB45309);

const _actionColors = {
  ActionType.send: Color(0xFF334155),
  ActionType.reply: Color(0xFF0F766E),
  ActionType.when: Color(0xFFC2410C),
  ActionType.react: Color(0xFFBE185D),
  ActionType.wait: Color(0xFF0E7490),
  ActionType.log: Color(0xFF475569),
  ActionType.embed: Color(0xFF1D4ED8),
  ActionType.random: Color(0xFF9333EA),
  ActionType.dm: Color(0xFF0F766E),
  ActionType.role: Color(0xFF15803D),
  ActionType.delete: Color(0xFFB91C1C),
  ActionType.echo: Color(0xFFA21CAF),
  ActionType.mention: Color(0xFF2563EB),
  ActionType.nick: Color(0xFF0D9488),
  ActionType.pin: Color(0xFFD97706),
  ActionType.typing: Color(0xFF64748B),
  ActionType.repeat: Color(0xFFEA580C),
  ActionType.status: Color(0xFF7E22CE),
  ActionType.dice: Color(0xFF4D7C0F),
  ActionType.count: Color(0xFF0369A1),
  ActionType.unrole: Color(0xFF9F1239),
  ActionType.thread: Color(0xFF57534E),
  ActionType.timeout: Color(0xFF7F1D1D),
  ActionType.image: Color(0xFF7F1D1D),
  ActionType.serverSetup: Color(0xFF7F1D1D),
  ActionType.rolePanel: Color(0xFF7F1D1D),
  ActionType.forward: Color(0xFF7F1D1D),
  ActionType.ask: Color(0xFF7F1D1D),
};

/// Snap blocks together, then turn them into bot code.
class BuilderPage extends StatefulWidget {
  const BuilderPage({super.key, this.blocks});

  /// Blocks to edit. A working example is used when none are given.
  final List<TriggerBlock>? blocks;

  @override
  State<BuilderPage> createState() => _BuilderPageState();
}

class _BuilderPageState extends State<BuilderPage> {
  late final List<TriggerBlock> _blocks =
      widget.blocks ??
      [
        TriggerBlock(
          TriggerType.command,
          actions: [ActionBlock(ActionType.send)],
        ),
      ];

  Future<T?> _pick<T>(
    String title,
    List<T> items,
    String Function(T) label,
    IconData Function(T) icon,
  ) => showModalBottomSheet<T>(
    context: context,
    backgroundColor: context.colors.surface,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 17)),
            for (final item in items)
              ListTile(
                leading: Icon(icon(item)),
                title: Text(label(item)),
                onTap: () => Navigator.of(context).pop(item),
              ),
          ],
        ),
      ),
    ),
  );

  /// Removes a block, with a way back in case it was a slip.
  void _remove<T>(List<T> list, T item) {
    final at = list.indexOf(item);
    if (at < 0) return;
    setState(() => list.removeAt(at));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(trData(context, 'ลบบล็อกแล้ว')),
          persist: false,
          action: SnackBarAction(
            label: trData(context, 'เลิกทำ'),
            onPressed: () {
              if (mounted) {
                setState(() => list.insert(at.clamp(0, list.length), item));
              }
            },
          ),
        ),
      );
  }

  Future<void> _addTrigger() async {
    final type = await _pick(
      trData(context, 'เลือกเหตุการณ์'),
      TriggerType.values,
      (t) => trData(context, t.label),
      (t) => t.icon,
    );
    if (type != null && mounted) {
      setState(() => _blocks.add(TriggerBlock(type)));
    }
  }

  Future<void> _addAction(
    TriggerBlock trigger,
    List<ActionBlock> list,
    int depth,
  ) async {
    final type = await _pick(
      trData(context, 'ต่อบล็อกคำสั่ง'),
      [
        for (final a in trigger.allowed)
          if (!_container(a) || depth < _maxDepth) a,
      ],
      (a) => trData(context, a.label),
      (a) => a.icon,
    );
    if (type != null && mounted) {
      setState(() => list.add(ActionBlock(type)));
    }
  }

  void _drop(List<ActionBlock> list, int index, Object data) => setState(() {
    switch (data) {
      case ActionType type:
        list.insert(index, ActionBlock(type));
      case _Moving moving:
        final old = moving.from.indexOf(moving.block);
        if (old < 0) return;
        moving.from.removeAt(old);
        final shift = identical(moving.from, list) && old < index ? 1 : 0;
        list.insert(index - shift, moving.block);
    }
  });

  /// Whether a dragged block may go into [list], [depth] if/else levels down.
  bool _fits(
    TriggerBlock trigger,
    List<ActionBlock> list,
    int depth,
    Object data,
  ) => switch (data) {
    ActionType type =>
      trigger.allowed.contains(type) &&
          (!_container(type) || depth < _maxDepth),
    // A block cannot go inside itself.
    _Moving moving =>
      _allowed(trigger, moving.block) &&
          depth + moving.block.depth <= _maxDepth &&
          !_holds(moving.block, list),
    _ => false,
  };

  bool _container(ActionType type) =>
      type == ActionType.when || type == ActionType.repeat;

  /// Swaps two blocks of one list when one is dropped onto the other.
  void _swap(List<ActionBlock> list, ActionBlock a, ActionBlock b) {
    final i = list.indexOf(a), j = list.indexOf(b);
    if (i < 0 || j < 0) return;
    setState(() {
      list[i] = b;
      list[j] = a;
    });
  }

  bool _allowed(TriggerBlock trigger, ActionBlock block) =>
      trigger.allowed.contains(block.type) &&
      [...block.then, ...block.otherwise].every((a) => _allowed(trigger, a));

  bool _holds(ActionBlock block, List<ActionBlock> list) =>
      identical(block.then, list) ||
      identical(block.otherwise, list) ||
      [...block.then, ...block.otherwise].any((a) => _holds(a, list));

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        // Dropping an event block anywhere here starts a new stack.
        child: DragTarget<Object>(
          onWillAcceptWithDetails: (d) => d.data is TriggerType,
          onAcceptWithDetails: (d) =>
              setState(() => _blocks.add(TriggerBlock(d.data as TriggerType))),
          builder: (context, hovering, _) => ColoredBox(
            color: hovering.isEmpty
                ? Colors.transparent
                : _triggerColor.withValues(alpha: .12),
            // Not lazy: every stack stays built while dragging.
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'ลากบล็อกจากแถบด้านล่างมาต่อ กดค้างที่บล็อกเพื่อย้าย '
                    'ลากกลับลงแถบเพื่อลบ',
                    style: TextStyle(color: context.colors.muted),
                  ),
                  const SizedBox(height: 14),
                  for (final trigger in _blocks) _buildStack(trigger),
                  OutlinedButton.icon(
                    onPressed: _addTrigger,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(trData(context, 'เพิ่มเหตุการณ์')),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _blocks.isEmpty
                        ? null
                        : () => Navigator.of(
                            context,
                          ).push(SmoothPageRoute(BotLabPage(blocks: _blocks))),
                    icon: const Icon(Icons.chat_bubble_rounded),
                    label: Text(trData(context, 'ลองคุยกับบอท')),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _blocks.isEmpty
                        ? null
                        : () => Navigator.of(context).push(
                            SmoothPageRoute(
                              RunPage(code: generatePython(_blocks)),
                            ),
                          ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(trData(context, 'รันบอทจริง')),
                  ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: trData(context, 'ดูโค้ด'),
                    onPressed: _blocks.isEmpty
                        ? null
                        : () => Navigator.of(context)
                              .push(SmoothPageRoute(CodePage(blocks: _blocks))),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      _palette(),
    ],
  );

  /// Blocks to drag out. Also the bin for blocks dragged back.
  Widget _palette() => DragTarget<Object>(
    onWillAcceptWithDetails: (d) => d.data is _Moving || d.data is TriggerBlock,
    onAcceptWithDetails: (d) {
      switch (d.data) {
        case _Moving moving:
          _remove(moving.from, moving.block);
        case TriggerBlock trigger:
          _remove(_blocks, trigger);
      }
    },
    builder: (context, hovering, _) => Container(
      height: 112,
      width: double.infinity,
      color: hovering.isEmpty ? context.colors.surface : AppColors.pink,
      child: hovering.isNotEmpty
          ? Center(
              child: Text(
                trData(context, 'ปล่อยเพื่อลบ'),
                style: TextStyle(color: Colors.white, fontSize: 17),
              ),
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _row([
                  for (final t in TriggerType.values)
                    _source(t, trData(context, t.label), t.icon, _triggerColor),
                ]),
                const SizedBox(height: 8),
                _row([
                  for (final a in ActionType.values)
                    _source(
                      a,
                      trData(context, a.label),
                      a.icon,
                      _actionColors[a]!,
                    ),
                ]),
              ],
            ),
    ),
  );

  Widget _row(List<Widget> children) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(children: children),
  );

  Widget _source(Object data, String label, IconData icon, Color color) {
    final chip = _Chip(label: label, icon: icon, color: color);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Draggable<Object>(
        data: data,
        // Sideways swipes scroll the row; dragging upwards takes a block.
        affinity: Axis.vertical,
        feedback: chip,
        childWhenDragging: Opacity(opacity: .4, child: chip),
        child: chip,
      ),
    );
  }

  Widget _slot(
    TriggerBlock trigger,
    List<ActionBlock> list,
    int depth,
    int index,
  ) => DragTarget<Object>(
    key: ValueKey('slot-${identityHashCode(list)}-$index'),
    onWillAcceptWithDetails: (d) => _fits(trigger, list, depth, d.data),
    onAcceptWithDetails: (d) => _drop(list, index, d.data),
    builder: (context, hovering, _) {
      final empty = list.isEmpty;
      final active = hovering.isNotEmpty;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: active || empty ? 46 : 12,
        alignment: Alignment.center,
        decoration: active || empty
            ? BoxDecoration(
                color: AppColors.accent.withValues(alpha: active ? .35 : .1),
                borderRadius: BorderRadius.circular(10),
              )
            : null,
        child: empty && !active
            ? Text(trData(context, 'วางบล็อกตรงนี้'))
            : null,
      );
    },
  );

  /// Blocks of one list with a drop slot around each.
  List<Widget> _list(TriggerBlock trigger, List<ActionBlock> list, int depth) =>
      [
        for (var i = 0; i < list.length; i++) ...[
          _slot(trigger, list, depth, i),
          _buildAction(trigger, list, depth, list[i]),
        ],
        _slot(trigger, list, depth, list.length),
      ];

  Widget _buildStack(TriggerBlock trigger) {
    Widget head = _Block(
      color: _triggerColor,
      icon: trigger.type.icon,
      label: trData(context, trigger.type.label),
      field: trigger.type.field,
      value: trigger.value,
      onChanged: (v) => trigger.value = v,
      onDelete: () => _remove(_blocks, trigger),
      room: trigger.type == TriggerType.ready ? null : trigger.channel,
      onRoom: (v) => trigger.channel = v,
    );
    head = LongPressDraggable<Object>(
      data: trigger,
      feedback: _Chip(
        label: trData(context, trigger.type.label),
        icon: trigger.type.icon,
        color: _triggerColor,
      ),
      childWhenDragging: Opacity(opacity: .4, child: head),
      child: head,
    );
    return Padding(
      key: ObjectKey(trigger),
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          head,
          Padding(
            padding: const EdgeInsets.only(left: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _list(trigger, trigger.actions, 0),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _addAction(trigger, trigger.actions, 0),
              icon: const Icon(Icons.add_circle_outline_rounded),
              label: Text(trData(context, 'ต่อบล็อก')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAction(
    TriggerBlock trigger,
    List<ActionBlock> list,
    int depth,
    ActionBlock action,
  ) {
    final isWhen = action.type == ActionType.when;
    final container = action.isContainer;
    final color = _actionColors[action.type]!;
    final block = _Block(
      // A new condition starts with its own default text.
      key: ValueKey(action.condition),
      color: color,
      icon: action.type.icon,
      label: trData(context, action.type.label),
      field: isWhen ? action.condition.field : action.type.field,
      value: action.value,
      onChanged: (v) => action.value = v,
      onDelete: () => _remove(list, action),
      extra: action.type == ActionType.image
          ? TextButton.icon(
              onPressed: () async {
                final path = await pickBotPicture();
                if (path != null && mounted) {
                  // A new block object, so the text field shows the path.
                  final at = list.indexOf(action);
                  if (at < 0) return;
                  setState(
                    () => list[at] = ActionBlock(ActionType.image, path),
                  );
                }
              },
              icon: const Icon(Icons.photo_rounded),
              label: Text(trData(context, 'เลือกรูปจากเครื่อง')),
            )
          : isWhen
          ? DropdownButton<Condition>(
              value: action.condition,
              isExpanded: true,
              dropdownColor: color,
              style: const TextStyle(fontFamily: 'Mitr', color: Colors.white),
              items: [
                for (final c in Condition.values)
                  DropdownMenuItem(
                    value: c,
                    child: Text(trData(context, c.label)),
                  ),
              ],
              onChanged: (c) => setState(() {
                if (c == null || c == action.condition) return;
                action.condition = c;
                action.value = c.initial;
              }),
            )
          : null,
    );
    final draggable = DragTarget<Object>(
      onWillAcceptWithDetails: (d) =>
          d.data is _Moving &&
          identical((d.data as _Moving).from, list) &&
          (d.data as _Moving).block != action,
      onAcceptWithDetails: (d) =>
          _swap(list, (d.data as _Moving).block, action),
      builder: (context, hovering, _) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: hovering.isEmpty
              ? null
              : Border.all(color: Colors.white, width: 3),
        ),
        child: LongPressDraggable<Object>(
          data: _Moving(list, action),
          feedback: _Chip(
            label: trData(context, action.type.label),
            icon: action.type.icon,
            color: color,
          ),
          childWhenDragging: Opacity(opacity: .4, child: block),
          child: block,
        ),
      ),
    );
    if (!container) {
      return KeyedSubtree(key: ObjectKey(action), child: draggable);
    }
    return Column(
      key: ObjectKey(action),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        draggable,
        // The C shape: a coloured spine down the left of both branches.
        Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: color, width: 10)),
          ),
          padding: const EdgeInsets.only(left: 8, top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (name, branch) in [
                (
                  isWhen
                      ? trData(context, 'ให้ทำ')
                      : trData(context, 'ทำสิ่งเหล่านี้ซ้ำ'),
                  action.then,
                ),
                if (isWhen) (trData(context, 'ไม่งั้นให้ทำ'), action.otherwise),
              ]) ...[
                Row(
                  children: [
                    Expanded(child: Text(name)),
                    IconButton(
                      tooltip: tr(context, 'เพิ่มใน "$name"', 'Add to "$name"'),
                      onPressed: () => _addAction(trigger, branch, depth + 1),
                      icon: const Icon(Icons.add_circle_outline_rounded),
                    ),
                  ],
                ),
                ..._list(trigger, branch, depth + 1),
              ],
            ],
          ),
        ),
        Container(
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(8),
            ),
          ),
          margin: const EdgeInsets.only(right: 80),
        ),
      ],
    );
  }
}

/// An action block being dragged out of a stack.
class _Moving {
  const _Moving(this.from, this.block);

  final List<ActionBlock> from;
  final ActionBlock block;
}

/// Puzzle outline: a notch on top and a matching tab underneath.
class _BlockShape extends ShapeBorder {
  const _BlockShape();

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    const x = 20.0, wide = 30.0, deep = 7.0;
    Path tab(double top) => Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(rect.left + x, top, wide, deep),
          bottomLeft: const Radius.circular(7),
          bottomRight: const Radius.circular(7),
        ),
      );
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(10)));
    return Path.combine(
      PathOperation.union,
      Path.combine(PathOperation.difference, body, tab(rect.top)),
      tab(rect.bottom),
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}

ShapeDecoration _blockDecoration(Color color) => ShapeDecoration(
  color: color,
  shape: const _BlockShape(),
  shadows: [
    BoxShadow(color: AppColors.darken(color), offset: const Offset(0, 4)),
  ],
);

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.icon, required this.color});

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: _blockDecoration(color),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Mitr',
              fontSize: 13,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Block extends StatelessWidget {
  const _Block({
    super.key,
    this.extra,
    required this.color,
    required this.icon,
    required this.label,
    required this.field,
    required this.value,
    required this.onChanged,
    required this.onDelete,
    this.room,
    this.onRoom,
  });

  /// Room name typed on an event block; null hides the field.
  final String? room;
  final ValueChanged<String>? onRoom;

  final Widget? extra;
  final Color color;
  final IconData icon;
  final String label;
  final String? field;
  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 4, 4, 10),
    decoration: _blockDecoration(color),
    child: Theme(
      // Blocks are strong colours, so their contents stay light.
      data: ThemeData(brightness: Brightness.dark, fontFamily: 'Mitr'),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text(label)),
                IconButton(
                  tooltip: trData(context, 'ลบบล็อก'),
                  onPressed: onDelete,
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ),
            if (room != null)
              Padding(
                padding: const EdgeInsets.only(right: 8, top: 8),
                child: TextFormField(
                  initialValue: room,
                  onChanged: onRoom,
                  decoration: InputDecoration(
                    labelText: trData(context, 'ห้อง (เว้นว่าง = ไม่จำกัด)'),
                    isDense: true,
                  ),
                ),
              ),
            if (extra != null)
              Padding(
                padding: const EdgeInsets.only(right: 8, bottom: 8),
                child: extra,
              ),
            if (field != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextFormField(
                  initialValue: value,
                  onChanged: onChanged,
                  keyboardType:
                      const ['วินาที', 'เปอร์เซ็นต์', 'ครั้ง'].contains(field)
                      ? TextInputType.number
                      : TextInputType.text,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: Colors.black26,
                    labelText: trData(context, field!),
                    labelStyle: const TextStyle(color: Colors.white70),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// The generated code, with a copy button.
class CodePage extends StatefulWidget {
  const CodePage({super.key, required this.blocks});

  final List<TriggerBlock> blocks;

  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  bool _python = true;

  @override
  Widget build(BuildContext context) {
    final code = _python
        ? generatePython(widget.blocks)
        : generateJavaScript(widget.blocks);
    return Scaffold(
      appBar: AppBar(title: Text(trData(context, 'โค้ดบอทของคุณ'))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('Python')),
                  ButtonSegment(value: false, label: Text('JavaScript')),
                ],
                selected: {_python},
                onSelectionChanged: (v) => setState(() => _python = v.first),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: cardDecoration(context),
                  child: SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SelectableText(
                        code,
                        style: const TextStyle(
                          fontFamily: codeFont,
                          fontFamilyFallback: codeFontFallback,
                          fontSize: 12,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'ตั้งค่า DISCORD_TOKEN เป็น environment variable ก่อนรัน '
                'และเปิด Intents ใน Developer Portal',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.colors.muted, fontSize: 12),
              ),
              const SizedBox(height: 10),
              if (_python) ...[
                OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.of(context)
                          .push(SmoothPageRoute(RunPage(code: code))),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(trData(context, 'แก้และรัน')),
                ),
                const SizedBox(height: 8),
              ],
              PrimaryButton(
                label: trData(context, 'คัดลอกโค้ด'),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final copied = trData(context, 'คัดลอกโค้ดแล้ว');
                  await Clipboard.setData(ClipboardData(text: code));
                  messenger.showSnackBar(SnackBar(content: Text(copied)));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
