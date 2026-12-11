import 'package:flutter/material.dart';

import '../data/blocks.dart';
import '../data/templates.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/role_list_field.dart';
import '../widgets/smooth_page_route.dart';
import 'bot_lab_page.dart';

/// Switch templates on, name the bot and keep it. Pops with its blocks.
class CombinePage extends StatefulWidget {
  const CombinePage({super.key, this.admin = false});

  /// Admins also get the server care templates.
  final bool admin;

  @override
  State<CombinePage> createState() => _CombinePageState();
}

class _CombinePageState extends State<CombinePage> {
  /// Switched on to begin with: a support server.
  static const _support = [
    'บอทดูแลเซิร์ฟเวอร์',
    'บอทเสนอความคิดเห็น',
    'บอทช่วยเหลือ',
    'บอทต้อนรับ',
  ];

  late final _templates = [
    for (final t in botTemplates)
      if (widget.admin || !t.adminOnly) t,
  ];
  late final _on = {
    if (widget.admin) ..._support else ...['บอทช่วยเหลือ', 'บอทรับยศ'],
  };
  late String _project = widget.admin ? 'RazySupport' : 'บอทรวมของฉัน';
  late final _values = <TemplateField, String>{
    if (widget.admin) TemplateField.name: 'RazySupport',
  };

  List<TriggerBlock> _build() =>
      combineTemplates(_templates.where((t) => _on.contains(t.title)), _values);

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  void _create() {
    if (_on.isEmpty) return _say('เปิดอย่างน้อย 1 เทมเพลต');
    if (_project.trim().isEmpty) return _say('ตั้งชื่อก่อนสร้าง');
    final blocks = _build();
    if (!ProgressScope.read(context).saveProject(_project, blocks)) {
      return _say(
        'เก็บครบ ${LearnerProgress.maxProjects} อันแล้ว ลบอันเก่าก่อน',
      );
    }
    Navigator.of(context).pop(blocks);
  }

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('รวมเทมเพลต')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (progress.projectNames.isNotEmpty) ...[
              const Text('ที่สร้างไว้'),
              for (final name in progress.projectNames)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.folder_rounded),
                  title: Text(name),
                  trailing: IconButton(
                    tooltip: 'ลบ $name',
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => progress.deleteProject(name),
                  ),
                  onTap: () =>
                      Navigator.of(context).pop(progress.loadProject(name)),
                ),
              const Divider(height: 32),
            ],
            TextFormField(
              key: const ValueKey('combine-project'),
              initialValue: _project,
              onChanged: (v) => _project = v,
              maxLength: 30,
              decoration: const InputDecoration(labelText: 'ชื่อที่บันทึก'),
            ),
            for (final field in TemplateField.values)
              if (field == TemplateField.role || field == TemplateField.devRole)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: RoleListField(
                    label: field.label,
                    initial: field.initial,
                    onChanged: (v) => _values[field] = v,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    initialValue: _values[field] ?? field.initial,
                    onChanged: (v) => _values[field] = v,
                    decoration: InputDecoration(labelText: field.label),
                  ),
                ),
            for (final template in _templates)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(template.title),
                subtitle: Text(
                  template.text,
                  style: TextStyle(color: context.colors.muted, fontSize: 12),
                ),
                value: _on.contains(template.title),
                onChanged: (v) => setState(
                  () =>
                      v ? _on.add(template.title) : _on.remove(template.title),
                ),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () =>
                  Navigator.of(context)
                      .push(SmoothPageRoute(BotLabPage(blocks: _build()))),
              icon: const Icon(Icons.chat_bubble_rounded),
              label: const Text('ลองคุยก่อน'),
            ),
            const SizedBox(height: 8),
            PrimaryButton(label: 'สร้าง', onPressed: _create),
          ],
        ),
      ),
    );
  }
}
