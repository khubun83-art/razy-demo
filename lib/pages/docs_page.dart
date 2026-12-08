import 'package:flutter/material.dart';

import '../data/discord_docs.dart';
import '../theme.dart';
import '../widgets/smooth_page_route.dart';
import 'api_page.dart';
import 'guide_page.dart';

/// The discord.py reading library, one entry per category.
class DocsPage extends StatelessWidget {
  const DocsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('เอกสาร discord.py')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.code_rounded, color: AppColors.purple),
              title: const Text('Syntax ทั้งหมดของ API'),
              subtitle: const Text('discord.py 2.7.1 แยกเป็นบท มีช่องค้นหา'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  Navigator.of(context).push(SmoothPageRoute(const ApiPage())),
            ),
          ),
          for (final category in discordDocs)
            Card(
              child: ListTile(
                leading: Icon(category.icon, color: AppColors.cyan),
                title: Text(category.title),
                subtitle: Text(category.subtitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  SmoothPageRoute(
                    GuidePage.reference(
                      title: category.title,
                      sections: category.sections,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
