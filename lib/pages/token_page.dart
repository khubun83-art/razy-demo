import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/bot_token.dart';
import '../state/fingerprint.dart';
import '../state/token_vault.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/token_dialogs.dart';

/// The saved bot tokens. Seeing or using one needs the password or a scan.
class TokenPage extends StatefulWidget {
  const TokenPage({super.key});

  @override
  State<TokenPage> createState() => _TokenPageState();
}

class _TokenPageState extends State<TokenPage> {
  List<String> _names = const [];
  bool _canScan = false;
  bool _scanOn = false;
  bool _busy = false;
  String _name = '';
  String _token = '';
  String _password = '';

  /// Clears the form after a save.
  int _form = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final names = await tokenVault.names();
    final canScan = await fingerprint.available();
    final scanOn = await fingerprint.enabled();
    if (!mounted) return;
    setState(() {
      _names = names;
      _canScan = canScan;
      _scanOn = scanOn;
    });
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    final name = _name.trim(), token = _token.trim();
    if (name.isEmpty || token.isEmpty) return _say('ใส่ชื่อบอทและ Token');
    if (_password.length < TokenVault.minPassword) {
      return _say('รหัสผ่านอย่างน้อย ${TokenVault.minPassword} ตัว');
    }
    setState(() => _busy = true);
    var saved = false;
    try {
      saved = await tokenVault.add(name, token, _password);
    } catch (_) {
      // Reported below.
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (saved) {
        _name = _token = _password = '';
        _form++;
      }
    });
    _say(
      saved
          ? 'บันทึก "$name" แล้ว'
          : 'บันทึกไม่ได้ ต้องใช้รหัสผ่านเดิม และเก็บได้ ${TokenVault.maxTokens} อัน',
    );
    await _load();
  }

  Future<void> _view(String name) async {
    final password = await unlockTokens(context);
    if (password == null || !mounted) return;
    final token = await tokenVault.read(name, password);
    if (!mounted) return;
    if (token == null) return _say('รหัสผ่านไม่ถูกต้อง');
    final use = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(name),
        content: SelectableText(token),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: token));
              Navigator.of(context).pop(false);
            },
            child: const Text('คัดลอก'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ใช้ตอนนี้'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('ปิด'),
          ),
        ],
      ),
    );
    if (use == true && mounted) {
      botToken = token;
      _say('ใช้ "$name" จนกว่าจะปิดแอป');
    }
  }

  Future<void> _delete(String name) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('ลบ "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await tokenVault.remove(name);
    // The last one takes the stored password with it.
    if ((await tokenVault.names()).isEmpty) await fingerprint.disable();
    botToken = '';
    await _load();
  }

  Future<void> _toggleScan(bool on) async {
    if (!on) {
      await fingerprint.disable();
      return _load();
    }
    final password = await askTokenPassword(context);
    if (password == null || !mounted) return;
    if (!await tokenVault.check(password)) return _say('รหัสผ่านไม่ถูกต้อง');
    if (!await fingerprint.enable(password)) _say('สแกนนิ้วไม่สำเร็จ');
    await _load();
  }

  Widget _field(
    String key,
    String label,
    ValueChanged<String> onChanged, {
    bool hidden = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      key: ValueKey('$key-$_form'),
      onChanged: onChanged,
      obscureText: hidden,
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(labelText: label),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Token ของบอท')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_names.isEmpty) const Text('ยังไม่มี Token ที่บันทึกไว้'),
          for (final name in _names)
            Card(
              child: ListTile(
                leading: const Icon(Icons.lock_rounded),
                title: Text(name),
                subtitle: const Text('แตะเพื่อดูหรือใช้'),
                trailing: IconButton(
                  tooltip: 'ลบ $name',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _delete(name),
                ),
                onTap: () => _view(name),
              ),
            ),
          if (_canScan && _names.isNotEmpty)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.fingerprint_rounded),
              title: const Text('ปลดล็อกด้วยลายนิ้วมือ'),
              value: _scanOn,
              onChanged: _toggleScan,
            ),
          const Divider(height: 32),
          const Text('เพิ่ม Token'),
          const SizedBox(height: 8),
          _field('token-name', 'ชื่อบอท', (v) => _name = v),
          _field('token-value', 'Token', (v) => _token = v, hidden: true),
          _field(
            'token-password',
            _names.isEmpty ? 'ตั้งรหัสผ่าน' : 'รหัสผ่านเดิม',
            (v) => _password = v,
            hidden: true,
          ),
          Text(
            'ลืมรหัสผ่านแล้วกู้ไม่ได้ และห้ามส่ง Token ให้ใคร',
            style: TextStyle(color: context.colors.muted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: _busy ? 'กำลังบันทึก...' : 'บันทึก',
            onPressed: _busy ? null : _save,
          ),
        ],
      ),
    ),
  );
}
