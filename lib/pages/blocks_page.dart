import 'package:flutter/material.dart';

import '../data/lang.dart';
import '../data/en_ui.dart';
import '../data/blocks.dart';
import '../state/progress.dart';
import 'builder_page.dart';

/// The block builder with save and open for the learner's projects. Leaving
/// the page keeps the blocks as a draft.
class BlocksPage extends StatefulWidget {
  const BlocksPage({super.key, required this.blocks});

  /// Edited in place, so the caller keeps them when the page closes.
  final List<TriggerBlock> blocks;

  @override
  State<BlocksPage> createState() => _BlocksPageState();
}

class _BlocksPageState extends State<BlocksPage> {
  late final LearnerProgress _progress;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _progress = ProgressScope.read(context);
  }

  @override
  void dispose() {
    final blocks = widget.blocks;
    // After this frame: telling listeners while the tree closes is not safe.
    Future.microtask(() => _progress.saveDraft(blocks));
    super.dispose();
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    var name = '';
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(trData(context, 'บันทึกโปรเจกต์')),
        content: TextField(
          autofocus: true,
          maxLength: 30,
          decoration: InputDecoration(
            hintText: trData(context, 'ชื่อโปรเจกต์'),
          ),
          onChanged: (value) => name = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(trData(context, 'ยกเลิก')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(name),
            child: Text(trData(context, 'บันทึก')),
          ),
        ],
      ),
    );
    if (chosen == null || !mounted) return;
    if (_progress.saveProject(chosen, widget.blocks)) {
      _say(tr(context, 'บันทึกแล้ว', 'Saved'));
    } else {
      _say(
        chosen.trim().isEmpty
            ? trData(context, 'ตั้งชื่อก่อนบันทึก')
            : 'เก็บได้สูงสุด ${LearnerProgress.maxProjects} โปรเจกต์ ลบอันเก่าก่อน',
      );
    }
  }

  Future<void> _open() async {
    final name = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => SafeArea(
          child: _progress.projectNames.isEmpty
              ? Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(trData(context, 'ยังไม่มีโปรเจกต์ที่บันทึกไว้')),
                )
              : ListView(
                  shrinkWrap: true,
                  children: [
                    for (final n in _progress.projectNames)
                      ListTile(
                        leading: const Icon(Icons.folder_rounded),
                        title: Text(n),
                        trailing: IconButton(
                          tooltip: tr(context, 'ลบ $n', 'Delete $n'),
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () {
                            _progress.deleteProject(n);
                            setSheet(() {});
                          },
                        ),
                        onTap: () => Navigator.of(context).pop(n),
                      ),
                  ],
                ),
        ),
      ),
    );
    final loaded = name == null ? null : _progress.loadProject(name);
    if (loaded == null) return;
    setState(() {
      widget.blocks
        ..clear()
        ..addAll(loaded);
      // A new key makes the builder start over from the loaded blocks.
      _generation++;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(trData(context, 'ต่อบล็อก')),
      actions: [
        IconButton(
          tooltip: trData(context, 'เปิดโปรเจกต์'),
          onPressed: _open,
          icon: const Icon(Icons.folder_open_rounded),
        ),
        IconButton(
          tooltip: trData(context, 'บันทึกโปรเจกต์'),
          onPressed: _save,
          icon: const Icon(Icons.save_rounded),
        ),
      ],
    ),
    body: SafeArea(
      child: BuilderPage(key: ValueKey(_generation), blocks: widget.blocks),
    ),
  );
}
