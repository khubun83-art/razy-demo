import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/lang.dart';
import '../data/en_ui.dart';
import '../data/blocks.dart';
import '../data/key_hash.dart';
import '../data/templates.dart';
import '../state/community.dart';
import '../state/bot_picture.dart';
import '../theme.dart';
import 'combine_page.dart';
import '../widgets/primary_button.dart';
import '../widgets/role_list_field.dart';
import '../widgets/smooth_page_route.dart';
import 'bot_lab_page.dart';
import 'run_page.dart';
import '../widgets/shared_code.dart';

/// Ready-made bots. Pops with the chosen blocks.
class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(trData(context, 'เทมเพลตบอท'))),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.dashboard_customize_rounded),
              label: Text(trData(context, 'รวมหลายเทมเพลต')),
              onPressed: () async {
                final navigator = Navigator.of(context);
                final blocks = await navigator.push<List<TriggerBlock>>(
                  MaterialPageRoute(builder: (_) => const CombinePage()),
                );
                if (blocks != null) navigator.pop(blocks);
              },
            ),
          ),
          for (final template in botTemplates.where((t) => !t.adminOnly))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                decoration: cardDecoration(context),
                child: Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    leading: Icon(template.icon, color: AppColors.accent),
                    title: Text(trData(context, template.title)),
                    subtitle: Text(trData(context, template.text)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _fill(context, template),
                  ),
                ),
              ),
            ),
          if (Firebase.apps.isNotEmpty)
            FutureBuilder<List<SharedTemplate>>(
              future: FirestoreCommunity().approvedTemplates(),
              builder: (context, snapshot) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (snapshot.data?.isNotEmpty ?? false)
                    Text(trData(context, 'จากนักพัฒนา')),
                  for (final t in snapshot.data ?? const <SharedTemplate>[])
                    ListTile(
                      leading: const Icon(Icons.people_rounded),
                      title: Text(t.title),
                      subtitle: Text(
                        tr(context, 'โดย ${t.author}', 'by ${t.author}'),
                      ),
                      onTap: () async {
                        if (t.code.isEmpty) {
                          return Navigator.of(context).pop(t.blocks);
                        }
                        final run = await reviewCode(
                          context,
                          t.title,
                          t.code,
                          action: trData(context, 'ไปหน้ารัน'),
                        );
                        if (run && context.mounted) {
                          Navigator.of(context)
                              .push(SmoothPageRoute(RunPage(code: t.code)));
                        }
                      },
                    ),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  Future<void> _fill(BuildContext context, BotTemplate template) async {
    final navigator = Navigator.of(context);
    final blocks = await fillTemplate(context, template);
    if (blocks != null) navigator.pop(blocks);
  }
}

/// The sheet where a template is filled in. Null when closed.
Future<List<TriggerBlock>?> fillTemplate(
  BuildContext context,
  BotTemplate template,
) => showModalBottomSheet<List<TriggerBlock>>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _TemplateSheet(template: template),
);

class _TemplateSheet extends StatefulWidget {
  const _TemplateSheet({required this.template});

  final BotTemplate template;

  @override
  State<_TemplateSheet> createState() => _TemplateSheetState();
}

class _TemplateSheetState extends State<_TemplateSheet> {
  final _values = <TemplateField, String>{};
  late final _on = {...widget.template.defaults};
  String _question = '';
  final _off = <String>{};
  List<String> _keys = const [];
  int _picked = 0;

  @override
  void initState() {
    super.initState();
    _loadKeys();
  }

  /// Only an admin can read the approved developers' keys.
  Future<void> _loadKeys() async {
    if (Firebase.apps.isEmpty) return;
    try {
      final keys = await FirestoreCommunity().approvedKeys();
      final hashes = [for (final k in keys) await hashKey(k)];
      if (mounted) setState(() => _keys = hashes);
    } catch (_) {
      // Not an admin: the dev choice then accepts no key.
    }
  }

  List<TriggerBlock> _all() =>
      widget.template.build(_values, on: _on, question: _question);

  List<TriggerBlock> _build() {
    var blocks = _all();
    if (_off.isNotEmpty) {
      final name = _values[TemplateField.name]?.trim() ?? '';
      blocks = withHelp(
        [
          for (final b in blocks)
            if (!(b.isSlash && _off.contains(b.slashName))) b,
        ],
        name.isEmpty ? TemplateField.name.initial : name,
        _values[TemplateField.room]?.trim() ?? '',
      );
    }
    for (final b in blocks) {
      for (final a in b.actions) {
        if (a.type == ActionType.rolePanel) a.keys = _keys;
      }
    }
    return blocks;
  }

  Future<void> _pickPicture() async {
    final path = await pickBotPicture();
    if (path == null || !mounted) return;
    setState(() {
      _values[TemplateField.image] = path;
      _picked++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final template = widget.template;
    return SingleChildScrollView(
      // Stays above the keyboard.
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            trData(context, template.title),
            style: const TextStyle(fontSize: 18),
          ),
          for (final field in template.fields)
            if (field == TemplateField.role || field == TemplateField.devRole)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: RoleListField(
                  label: trData(context, field.label),
                  initial: field.initial,
                  onChanged: (v) => _values[field] = v,
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: TextFormField(
                  key: ValueKey(
                    field == TemplateField.image
                        ? 'template-image-$_picked'
                        : 'template-${field.name}',
                  ),
                  initialValue: _values[field] ?? field.initial,
                  onChanged: (v) => _values[field] = v,
                  decoration: InputDecoration(
                    labelText: trData(context, field.label),
                  ),
                ),
              ),
          if (template.fields.contains(TemplateField.image))
            OutlinedButton.icon(
              onPressed: _pickPicture,
              icon: const Icon(Icons.photo_rounded),
              label: Text(trData(context, 'เลือกรูปจากเครื่อง')),
            ),
          if (_all().where((b) => b.isSlash && b.slashName != 'help').length >
              1)
            Wrap(
              spacing: 8,
              children: [
                for (final c in {
                  for (final b in _all())
                    if (b.isSlash && b.slashName != 'help') b.slashName,
                })
                  FilterChip(
                    label: Text('/$c'),
                    selected: !_off.contains(c),
                    onSelected: (v) =>
                        setState(() => v ? _off.remove(c) : _off.add(c)),
                  ),
              ],
            ),
          if (template.title.contains('person/dev') && _keys.isEmpty)
            Text(
              trData(
                context,
                'ยังไม่มี dev key (ต้องเป็นผู้ดูแลและมีคนที่อนุมัติแล้ว)',
              ),
            ),
          for (final option in template.options)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(trData(context, option.label)),
              value: _on.contains(option),
              onChanged: (v) =>
                  setState(() => v ? _on.add(option) : _on.remove(option)),
            ),
          if (_on.contains(TemplateOption.askOther))
            TextFormField(
              key: const ValueKey('template-question'),
              initialValue: _question,
              onChanged: (v) => _question = v,
              maxLength: 45,
              decoration: InputDecoration(
                labelText: trData(context, 'คำถามของฉัน'),
              ),
            ),
          if (_on.any((o) => o.isQuestion))
            Text(
              trData(
                context,
                'บอทแสดงคำตอบให้เฉพาะคนตอบ และไม่เก็บไว้ ถามเท่าที่จำเป็น',
              ),
              style: TextStyle(color: context.colors.muted, fontSize: 12),
            ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(context)
                    .push(SmoothPageRoute(BotLabPage(blocks: _build()))),
            icon: const Icon(Icons.chat_bubble_rounded),
            label: Text(trData(context, 'ลองคุยก่อน')),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: trData(context, 'ใช้เทมเพลตนี้'),
            onPressed: () => Navigator.of(context).pop(_build()),
          ),
        ],
      ),
    );
  }
}
