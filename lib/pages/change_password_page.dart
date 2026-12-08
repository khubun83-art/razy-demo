import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/password.dart';
import '../widgets/primary_button.dart';

/// Checks the current password again, then sets the new one.
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key, this.onChange});

  /// Replaces the Firebase call in tests.
  final Future<void> Function(String current, String next)? onChange;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _hidden = true;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  static Future<void> _firebase(String current, String next) async {
    final user = FirebaseAuth.instance.currentUser!;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: current),
    );
    await user.updatePassword(next);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await (widget.onChange ?? _firebase)(_current.text, _next.text);
      messenger.showSnackBar(
        const SnackBar(content: Text('เปลี่ยนรหัสผ่านแล้ว')),
      );
      if (mounted) navigator.pop();
    } on FirebaseAuthException catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (error.code) {
            'wrong-password' ||
            'invalid-credential' => 'รหัสผ่านปัจจุบันไม่ถูกต้อง',
            'too-many-requests' => 'ลองหลายครั้งเกินไป รอสักครู่',
            'network-request-failed' => 'ไม่มีอินเทอร์เน็ต',
            _ => 'เปลี่ยนรหัสผ่านไม่สำเร็จ (${error.code})',
          }),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String? Function(String?) validator,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      obscureText: _hidden,
      validator: validator,
      decoration: InputDecoration(labelText: label),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('เปลี่ยนรหัสผ่าน')),
    body: Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _field(
              'รหัสผ่านปัจจุบัน',
              _current,
              (v) => v == null || v.isEmpty ? 'กรุณากรอกรหัสผ่าน' : null,
            ),
            _field('รหัสผ่านใหม่', _next, validateNewPassword),
            _field(
              'ยืนยันรหัสผ่านใหม่',
              _confirm,
              (v) => v == _next.text ? null : 'รหัสผ่านไม่ตรงกัน',
            ),
            SwitchListTile(
              title: const Text('แสดงรหัสผ่าน'),
              value: !_hidden,
              onChanged: (show) => setState(() => _hidden = !show),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: _busy ? 'กำลังบันทึก...' : 'บันทึกรหัสผ่านใหม่',
              onPressed: _busy ? null : _save,
            ),
          ],
        ),
      ),
    ),
  );
}
