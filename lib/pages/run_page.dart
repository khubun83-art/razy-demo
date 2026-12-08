import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../widgets/primary_button.dart';

const sampleCode = '''name = input("ชื่อของคุณ: ")
for i in range(3):
    print(f"สวัสดี {name} {i + 1}")
''';

/// Edit Python and run it with the interpreter built into the app.
class RunPage extends StatefulWidget {
  const RunPage({super.key, this.code = sampleCode});

  final String code;

  @override
  State<RunPage> createState() => _RunPageState();
}

class _RunPageState extends State<RunPage> {
  static const _python = MethodChannel('razybot/python');

  // Kept in memory only, while the app is open. Never saved.
  static String _token = '';

  late final _code = TextEditingController(text: widget.code);
  final _line = TextEditingController();
  Timer? _poll;
  bool _running = false;
  String _output = '';

  @override
  void initState() {
    super.initState();
    // A bot started earlier keeps running while other pages are open.
    _call('state', quiet: true);
  }

  @override
  void dispose() {
    _poll?.cancel();
    _code.dispose();
    _line.dispose();
    super.dispose();
  }

  Future<void> _call(
    String method, {
    Map<String, String>? arguments,
    bool quiet = false,
  }) async {
    try {
      final state = await _python.invokeMapMethod<String, Object>(
        method,
        arguments,
      );
      if (!mounted || state == null) return;
      setState(() {
        _running = state['running'] == true;
        _output = state['output'] as String? ?? '';
      });
      if (_running) {
        _poll ??= Timer.periodic(
          const Duration(milliseconds: 500),
          (_) => _call('state'),
        );
      } else {
        _poll?.cancel();
        _poll = null;
      }
    } catch (error) {
      _poll?.cancel();
      _poll = null;
      if (!mounted || quiet) return;
      setState(() {
        _running = false;
        _output = 'รัน Python ไม่ได้ (ใช้ได้บน Android เท่านั้น)\n$error';
      });
    }
  }

  Future<void> _run() async {
    FocusScope.of(context).unfocus();
    setState(() => _output = 'กำลังรัน...');
    await _call('run', arguments: {'code': _code.text, 'token': _token.trim()});
  }

  void _send() {
    final line = _line.text;
    _line.clear();
    _call('send', arguments: {'line': line});
  }

  Widget _panel(Widget child) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.codeBackground,
      borderRadius: BorderRadius.circular(14),
    ),
    child: child,
  );

  static const _mono = TextStyle(
    color: AppColors.codeText,
    fontFamily: 'monospace',
    fontSize: 13,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('รันโค้ด Python')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          ExpansionTile(
            title: const Text('Token ของบอท (ถ้าจะรันบอท)'),
            childrenPadding: const EdgeInsets.only(bottom: 8),
            children: [
              TextFormField(
                initialValue: _token,
                onChanged: (value) => _token = value,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: 'DISCORD_TOKEN',
                  helperText: 'ไม่ถูกบันทึก ปิดแอปแล้วหาย',
                ),
              ),
            ],
          ),
          _panel(
            TextField(
              key: const ValueKey('code-editor'),
              controller: _code,
              style: _mono,
              minLines: 10,
              maxLines: 20,
              autocorrect: false,
              enableSuggestions: false,
              // Curly quotes and long dashes would break the code.
              smartQuotesType: SmartQuotesType.disabled,
              smartDashesType: SmartDashesType.disabled,
              keyboardType: TextInputType.multiline,
              decoration: const InputDecoration.collapsed(hintText: 'โค้ด'),
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(label: 'รัน', onPressed: _run),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _running ? () => _call('stop') : null,
            icon: const Icon(Icons.stop_rounded),
            label: const Text('หยุด'),
          ),
          const SizedBox(height: 12),
          const Text('ผลลัพธ์'),
          const SizedBox(height: 6),
          _panel(SelectableText(_output.isEmpty ? '—' : _output, style: _mono)),
          if (_running) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _line,
              onSubmitted: (_) => _send(),
              autocorrect: false,
              decoration: InputDecoration(
                hintText: 'พิมพ์ตอบ input()',
                suffixIcon: IconButton(
                  onPressed: _send,
                  icon: const Icon(Icons.send_rounded),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
