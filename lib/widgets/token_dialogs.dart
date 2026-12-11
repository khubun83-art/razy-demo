import 'package:flutter/material.dart';

import '../state/bot_token.dart';
import '../state/token_vault.dart';

/// Asks for the token and whether to remember it behind a password.
Future<void> editToken(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _TokenDialog());

/// The password for the remembered token, or null when cancelled.
Future<String?> askTokenPassword(BuildContext context) {
  var text = '';
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('ใส่รหัสผ่านของ Token'),
      content: TextField(
        key: const ValueKey('token-unlock'),
        autofocus: true,
        obscureText: true,
        onChanged: (v) => text = v,
        onSubmitted: (v) => Navigator.of(context).pop(v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ยกเลิก'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(text),
          child: const Text('ปลดล็อก'),
        ),
      ],
    ),
  );
}

class _TokenDialog extends StatefulWidget {
  const _TokenDialog();

  @override
  State<_TokenDialog> createState() => _TokenDialogState();
}

class _TokenDialogState extends State<_TokenDialog> {
  String _token = botToken;
  String _password = '';
  bool _remember = false;
  bool _saving = false;
  String? _error;

  Future<void> _use() async {
    final token = _token.trim();
    if (token.isEmpty) return setState(() => _error = 'ยังไม่ได้ใส่ Token');
    final navigator = Navigator.of(context);
    if (!_remember) {
      botToken = token;
      return navigator.pop();
    }
    if (_password.length < TokenVault.minPassword) {
      return setState(
        () => _error = 'รหัสผ่านอย่างน้อย ${TokenVault.minPassword} ตัว',
      );
    }
    setState(() => _saving = true);
    try {
      await tokenVault.save(token, _password);
      // From now on it is only readable with the password.
      botToken = '';
      navigator.pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'บันทึกไม่สำเร็จ';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Token ของบอท'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            key: const ValueKey('settings-token'),
            initialValue: _token,
            onChanged: (v) => _token = v,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: const InputDecoration(
              labelText: 'Token',
              helperText: 'ห้ามส่งให้ใคร',
            ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('จำไว้ในเครื่องนี้'),
            value: _remember,
            onChanged: (v) => setState(() => _remember = v ?? false),
          ),
          if (_remember)
            TextFormField(
              key: const ValueKey('settings-password'),
              onChanged: (v) => _password = v,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'ตั้งรหัสผ่าน',
                helperText: 'ต้องใส่ทุกครั้งที่รันบอท ลืมแล้วกู้ไม่ได้',
                helperMaxLines: 2,
              ),
            ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () async {
          final navigator = Navigator.of(context);
          botToken = '';
          await tokenVault.delete();
          navigator.pop();
        },
        child: const Text('ลบ Token'),
      ),
      FilledButton(
        onPressed: _saving ? null : _use,
        child: Text(_saving ? 'กำลังบันทึก...' : 'ใช้ Token นี้'),
      ),
    ],
  );
}
