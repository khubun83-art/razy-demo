import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/blocks.dart';
import '../data/templates.dart';
import '../state/community.dart';
import '../theme.dart';
import 'combine_page.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'bot_lab_page.dart';

/// Ready-made bots. Pops with the chosen blocks.
class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('เทมเพลตบอท')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: PrimaryButton(
              label: 'รวมหลายเทมเพลต / ของที่สร้างไว้',
              onPressed: () async {
                final navigator = Navigator.of(context);
                final blocks = await navigator.push<List<TriggerBlock>>(
                  MaterialPageRoute(builder: (_) => const CombinePage()),
                );
                if (blocks != null) navigator.pop(blocks);
              },
            ),
          ),
          for (final template in botTemplates)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                decoration: cardDecoration(context),
                child: Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    leading: Icon(template.icon, color: AppColors.accent),
                    title: Text(template.title),
                    subtitle: Text(template.text),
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
                    const Text('จากนักพัฒนา'),
                  for (final t in snapshot.data ?? const <SharedTemplate>[])
                    ListTile(
                      leading: const Icon(Icons.people_rounded),
                      title: Text(t.title),
                      subtitle: Text('โดย ${t.author}'),
                      onTap: () => Navigator.of(context).pop(t.blocks),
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
    final blocks = await showModalBottomSheet<List<TriggerBlock>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _TemplateSheet(template: template),
    );
    if (blocks != null) navigator.pop(blocks);
  }
}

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

  List<TriggerBlock> _build() =>
      widget.template.build(_values, on: _on, question: _question);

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
          Text(template.title, style: const TextStyle(fontSize: 18)),
          for (final field in template.fields)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: TextFormField(
                key: ValueKey('template-${field.name}'),
                initialValue: field.initial,
                onChanged: (v) => _values[field] = v,
                decoration: InputDecoration(labelText: field.label),
              ),
            ),
          for (final option in template.options)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(option.label),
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
              decoration: const InputDecoration(labelText: 'คำถามของฉัน'),
            ),
          if (_on.any((o) => o.isQuestion))
            Text(
              'บอทแสดงคำตอบให้เฉพาะคนตอบ และไม่เก็บไว้ ถามเท่าที่จำเป็น',
              style: TextStyle(color: context.colors.muted, fontSize: 12),
            ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(context)
                    .push(SmoothPageRoute(BotLabPage(blocks: _build()))),
            icon: const Icon(Icons.chat_bubble_rounded),
            label: const Text('ลองคุยก่อน'),
          ),
          const SizedBox(height: 8),
          PrimaryButton(
            label: 'ใช้เทมเพลตนี้',
            onPressed: () => Navigator.of(context).pop(_build()),
          ),
        ],
      ),
    );
  }
}
