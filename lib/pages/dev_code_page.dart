import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'run_page.dart';

/// Looks like a Discord bot token, which must never be shared.
final _token = RegExp(r'[\w-]{23,28}\.[\w-]{6}\.[\w-]{27,}');

/// A developer writes a code template, tries it, then sends it.
class DevCodePage extends StatefulWidget {
  const DevCodePage({super.key, required this.onSend});

  /// Throws when sending fails.
  final Future<void> Function(String title, String code) onSend;

  @override
  State<DevCodePage> createState() => _DevCodePageState();
}

class _DevCodePageState extends State<DevCodePage> {
  final _title = TextEditingController();
  final _code = TextEditingController(text: botTemplate);
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _code.dispose();
    super.dispose();
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _send() async {
    final title = _title.text.trim(), code = _code.text.trim();
    if (title.isEmpty || code.isEmpty) return _say('ใส่ชื่อและโค้ดก่อน');
    if (code.length > 20000) return _say('โค้ดยาวเกิน 20,000 ตัวอักษร');
    if (_token.hasMatch(code)) {
      return _say('มี Token ในโค้ด ลบออกแล้วใช้ os.environ แทน');
    }
    setState(() => _busy = true);
    try {
      await widget.onSend(title, code);
      if (mounted) _say('ส่ง "$title" ให้ผู้ดูแลตรวจแล้ว');
    } catch (_) {
      if (mounted) _say('ส่งไม่สำเร็จ ลองใหม่');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('เขียนเทมเพลตด้วยโค้ด')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _title,
            maxLength: 30,
            decoration: const InputDecoration(
              labelText: 'ชื่อเทมเพลต',
              counterText: '',
              helperText: 'ไม่เกิน 30 ตัวอักษร',
            ),
          ),
          TextField(
            controller: _code,
            minLines: 12,
            maxLines: 20,
            autocorrect: false,
            enableSuggestions: false,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            decoration: const InputDecoration(labelText: 'discord.py'),
          ),
          const SizedBox(height: 8),
          Text(
            'ลองรันให้ผ่านก่อนส่ง และห้ามใส่ Token ในโค้ด',
            style: TextStyle(color: context.colors.muted, fontSize: 12),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('ทดลองรัน'),
            onPressed: () =>
                Navigator.of(context)
                    .push(SmoothPageRoute(RunPage(code: _code.text))),
          ),
          const SizedBox(height: 8),
          PrimaryButton(label: 'ส่งตรวจ', onPressed: _busy ? null : _send),
        ],
      ),
    ),
  );
}
