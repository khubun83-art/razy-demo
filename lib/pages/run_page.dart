import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/primary_button.dart';

const sampleCode = '''name = "razybot"
for i in range(3):
    print(f"Hello from {name} {i + 1}")
''';

/// Edit Python and run it with tool/runner.py on the developer's computer.
class RunPage extends StatefulWidget {
  const RunPage({super.key, this.code = sampleCode});

  final String code;

  @override
  State<RunPage> createState() => _RunPageState();
}

class _RunPageState extends State<RunPage> {
  // Kept while the app is open, so the key is typed once.
  static String _address = 'http://10.0.2.2:8765';
  static String _key = '';

  late final _code = TextEditingController(text: widget.code);
  final _client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
  Timer? _poll;
  bool _running = false;
  String _output = '';

  @override
  void dispose() {
    _poll?.cancel();
    _client.close(force: true);
    _code.dispose();
    super.dispose();
  }

  Future<void> _call(String method, String path, [Object? body]) async {
    try {
      final request = await _client.openUrl(
        method,
        Uri.parse('${_address.trim()}$path'),
      );
      request.headers.set('X-Runner-Key', _key.trim());
      if (body != null) {
        request.headers.contentType = ContentType.json;
        // Send the length: the runner does not read chunked requests.
        final bytes = utf8.encode(jsonEncode(body));
        request.contentLength = bytes.length;
        request.add(bytes);
      }
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      final data =
          jsonDecode(await response.transform(utf8.decoder).join()) as Map;
      if (!mounted) return;
      if (response.statusCode != 200) {
        _show(
          response.statusCode == 403
              ? 'รหัสไม่ถูกต้อง ดูรหัสในหน้าต่าง runner'
              : 'ผิดพลาด: ${data['error']}',
        );
        return;
      }
      setState(() {
        _running = data['running'] as bool;
        final text = data['output'] as String;
        final exit = data['exit'];
        _output = _running || exit == null
            ? text
            : '$text\n[จบการทำงาน รหัส $exit]';
      });
      if (!_running) _poll?.cancel();
    } catch (error) {
      if (!mounted) return;
      _show(
        'ติดต่อ runner ไม่ได้\n'
        'เปิดบนคอมด้วย: python tool/runner.py\n\n$error',
      );
    }
  }

  void _show(String message) {
    _poll?.cancel();
    setState(() {
      _running = false;
      _output = message;
    });
  }

  Future<void> _run() async {
    FocusScope.of(context).unfocus();
    _poll?.cancel();
    setState(() {
      _running = true;
      _output = 'กำลังรัน...';
    });
    await _call('POST', '/run', {'code': _code.text});
    if (mounted && _running) {
      _poll = Timer.periodic(
        const Duration(seconds: 1),
        (_) => _call('GET', '/output'),
      );
    }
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
            title: const Text('ตั้งค่าการเชื่อมต่อ'),
            initiallyExpanded: _key.isEmpty,
            childrenPadding: const EdgeInsets.only(bottom: 8),
            children: [
              TextFormField(
                key: const ValueKey('runner-key'),
                initialValue: _key,
                onChanged: (value) => _key = value,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'รหัสจากหน้าต่าง runner',
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: _address,
                onChanged: (value) => _address = value,
                autocorrect: false,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(labelText: 'ที่อยู่'),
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
            onPressed: _running
                ? () {
                    _poll?.cancel();
                    _call('POST', '/stop');
                  }
                : null,
            icon: const Icon(Icons.stop_rounded),
            label: const Text('หยุด'),
          ),
          const SizedBox(height: 12),
          const Text('ผลลัพธ์'),
          const SizedBox(height: 6),
          _panel(SelectableText(_output.isEmpty ? '—' : _output, style: _mono)),
        ],
      ),
    ),
  );
}
