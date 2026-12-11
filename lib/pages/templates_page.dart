import 'package:flutter/material.dart';

import '../data/templates.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';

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
        ],
      ),
    ),
  );

  Future<void> _fill(BuildContext context, BotTemplate template) async {
    final values = <TemplateField, String>{};
    final navigator = Navigator.of(context);
    final use = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SingleChildScrollView(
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
                  onChanged: (v) => values[field] = v,
                  decoration: InputDecoration(labelText: field.label),
                ),
              ),
            const SizedBox(height: 14),
            PrimaryButton(
              label: 'ใช้เทมเพลตนี้',
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
    if (use == true) navigator.pop(template.build(values));
  }
}
