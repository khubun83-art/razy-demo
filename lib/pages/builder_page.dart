import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/blocks.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'run_page.dart';

const _triggerColor = Color(0xFFB45309);

const _actionColors = {
  ActionType.send: Color(0xFF4F46E5),
  ActionType.reply: Color(0xFF7C3AED),
  ActionType.react: Color(0xFFBE185D),
  ActionType.wait: Color(0xFF0E7490),
  ActionType.log: Color(0xFF475569),
};

/// Snap blocks together, then turn them into bot code.
class BuilderPage extends StatefulWidget {
  const BuilderPage({super.key});

  @override
  State<BuilderPage> createState() => _BuilderPageState();
}

class _BuilderPageState extends State<BuilderPage> {
  // Starts with a working example.
  final _blocks = <TriggerBlock>[
    TriggerBlock(TriggerType.command, actions: [ActionBlock(ActionType.send)]),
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

  Future<void> _addTrigger() async {
    final type = await _pick(
      'เลือกเหตุการณ์',
      TriggerType.values,
      (t) => t.label,
      (t) => t.icon,
    );
    if (type != null && mounted) {
      setState(() => _blocks.add(TriggerBlock(type)));
    }
  }

  Future<void> _addAction(TriggerBlock trigger) async {
    final type = await _pick(
      'ต่อบล็อกคำสั่ง',
      trigger.type.actions,
      (a) => a.label,
      (a) => a.icon,
    );
    if (type != null && mounted) {
      setState(() => trigger.actions.add(ActionBlock(type)));
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      Text(
        'เลือกเหตุการณ์ แล้วต่อบล็อกคำสั่งข้างใต้ กดลูกศรเพื่อสลับลำดับ',
        style: TextStyle(color: context.colors.muted),
      ),
      const SizedBox(height: 14),
      for (final trigger in _blocks) _buildStack(trigger),
      OutlinedButton.icon(
        onPressed: () =>
            Navigator.of(context).push(SmoothPageRoute(const RunPage())),
        icon: const Icon(Icons.play_arrow_rounded),
        label: const Text('เขียนและรันโค้ด Python'),
      ),
      const SizedBox(height: 8),
      OutlinedButton.icon(
        onPressed: _addTrigger,
        icon: const Icon(Icons.add_rounded),
        label: const Text('เพิ่มเหตุการณ์'),
      ),
      const SizedBox(height: 14),
      PrimaryButton(
        label: 'ดูโค้ด',
        onPressed: _blocks.isEmpty
            ? null
            : () =>
                  Navigator.of(context)
                      .push(SmoothPageRoute(CodePage(blocks: _blocks))),
      ),
    ],
  );

  Widget _buildStack(TriggerBlock trigger) => Padding(
    key: ObjectKey(trigger),
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Block(
          color: _triggerColor,
          icon: trigger.type.icon,
          label: trigger.type.label,
          field: trigger.type.field,
          value: trigger.value,
          onChanged: (v) => trigger.value = v,
          onDelete: () => setState(() => _blocks.remove(trigger)),
        ),
        for (var i = 0; i < trigger.actions.length; i++)
          Padding(
            key: ObjectKey(trigger.actions[i]),
            padding: const EdgeInsets.only(left: 18, top: 4),
            child: _Block(
              color: _actionColors[trigger.actions[i].type]!,
              icon: trigger.actions[i].type.icon,
              label: trigger.actions[i].type.label,
              field: trigger.actions[i].type.field,
              value: trigger.actions[i].value,
              onChanged: (v) => trigger.actions[i].value = v,
              onMoveUp: i == 0
                  ? null
                  : () => setState(() {
                      final a = trigger.actions.removeAt(i);
                      trigger.actions.insert(i - 1, a);
                    }),
              onDelete: () => setState(() => trigger.actions.removeAt(i)),
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(left: 18, top: 4),
          child: TextButton.icon(
            onPressed: () => _addAction(trigger),
            icon: const Icon(Icons.add_circle_outline_rounded),
            label: const Text('ต่อบล็อก'),
          ),
        ),
      ],
    ),
  );
}

class _Block extends StatelessWidget {
  const _Block({
    required this.color,
    required this.icon,
    required this.label,
    required this.field,
    required this.value,
    required this.onChanged,
    required this.onDelete,
    this.onMoveUp,
  });

  final Color color;
  final IconData icon;
  final String label;
  final String? field;
  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback onDelete;
  final VoidCallback? onMoveUp;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 4, 4, 10),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(color: AppColors.darken(color), offset: const Offset(0, 4)),
      ],
    ),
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
                if (onMoveUp != null)
                  IconButton(
                    tooltip: 'เลื่อนขึ้น',
                    onPressed: onMoveUp,
                    icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                  ),
                IconButton(
                  tooltip: 'ลบบล็อก',
                  onPressed: onDelete,
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ],
            ),
            if (field != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextFormField(
                  initialValue: value,
                  onChanged: onChanged,
                  keyboardType: field == 'วินาที'
                      ? TextInputType.number
                      : TextInputType.text,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: Colors.black26,
                    labelText: field,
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
      appBar: AppBar(title: const Text('โค้ดบอทของคุณ')),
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
                          fontFamily: 'monospace',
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
                  label: const Text('แก้และรัน'),
                ),
                const SizedBox(height: 8),
              ],
              PrimaryButton(
                label: 'คัดลอกโค้ด',
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await Clipboard.setData(ClipboardData(text: code));
                  messenger.showSnackBar(
                    const SnackBar(content: Text('คัดลอกโค้ดแล้ว')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
