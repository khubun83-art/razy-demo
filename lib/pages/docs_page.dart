import 'package:flutter/material.dart';

import '../data/discord_docs.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/smooth_page_route.dart';
import 'api_page.dart';
import 'guide_page.dart';

/// Chapter 0: the discord.py basics, one short part at a time.
class DocsPage extends StatelessWidget {
  const DocsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('บท 0: รู้จัก discord.py')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          for (var i = 0; i < discordDocs.length; i++)
            _part(context, i, discordDocs[i]),
          Card(
            child: ListTile(
              leading: const Icon(Icons.code_rounded, color: AppColors.accent),
              title: const Text('Syntax ทั้งหมดของ API'),
              subtitle: const Text('discord.py 2.7.1 แยกเป็นบท มีช่องค้นหา'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  Navigator.of(context).push(SmoothPageRoute(const ApiPage())),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _part(BuildContext context, int i, DocCategory category) {
    final done = ProgressScope.of(context).hasRead('doc-$i');
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: done ? AppColors.green : AppColors.accent,
          foregroundColor: Colors.white,
          child: done ? const Icon(Icons.check_rounded) : Text('${i + 1}'),
        ),
        title: Text(category.title),
        subtitle: Text(category.subtitle),
        trailing: Text('${category.sections.length} ขั้น'),
        onTap: () async {
          final progress = ProgressScope.read(context);
          final finished = await Navigator.of(context).push<Object?>(
            SmoothPageRoute(
              GuidePage.reference(
                title: category.title,
                sections: category.sections,
              ),
            ),
          );
          if (finished == true) progress.markRead('doc-$i');
        },
      ),
    );
  }
}
