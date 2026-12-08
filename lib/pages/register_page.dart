import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'app_loading_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.firebaseReady});

  final Future<void> firebaseReady;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  String? _validatePassword(String? value) {
    if (value == null || value.length < 8) {
      return 'รหัสผ่านต้องมีอย่างน้อย 8 ตัวอักษร';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'รหัสผ่านต้องมีตัวพิมพ์ใหญ่อย่างน้อย 1 ตัว (A-Z)';
    }
    return null;
  }

  Future<void> _createAccount() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      await widget.firebaseReady;
      if (Firebase.apps.isEmpty) {
        _showMessage('ยังไม่ได้ตั้งค่า Firebase สำหรับระบบสมัครสมาชิก');
        return;
      }
      final result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
      await result.user?.updateDisplayName(_name.text.trim());
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        SmoothPageRoute(const AppLoadingPage()),
        (route) => false,
      );
    } on FirebaseAuthException catch (error) {
      _showMessage('สมัครสมาชิกไม่สำเร็จ (${error.code})');
    } catch (error) {
      _showMessage('สมัครสมาชิกไม่สำเร็จ: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _decoration(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF8490A3)),
        filled: true,
        fillColor: const Color(0xFF29364A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        extendBodyBehindAppBar: false,
        appBar: AppBar(leading: const BackButton()),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Icon(Icons.person_add_alt_1_rounded,
                          size: 52, color: Color(0xFFD8A4FF)),
                      const SizedBox(height: 16),
                      const Text(
                        'สร้างบัญชีใหม่',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 27, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'สมัครเพื่อบันทึกความคืบหน้าการเรียน',
                        textAlign: TextAlign.center,
                        style:
                            TextStyle(color: Color(0xFFB7C1D1), fontSize: 13),
                      ),
                      const SizedBox(height: 28),
                      TextFormField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        decoration: _decoration('ชื่อที่ใช้แสดง',
                            Icons.person_outline),
                        validator: (value) => value != null &&
                                value.trim().isNotEmpty
                            ? null
                            : 'กรุณากรอกชื่อ',
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration:
                            _decoration('อีเมล', Icons.mail_outline),
                        validator: (value) => value != null &&
                                RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                    .hasMatch(value.trim())
                            ? null
                            : 'กรุณากรอกอีเมลให้ถูกต้อง',
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _password,
                        obscureText: _obscure,
                        decoration: _decoration(
                          'รหัสผ่าน',
                          Icons.key_outlined,
                        ).copyWith(
                          helperText:
                              'อย่างน้อย 8 ตัวอักษร และมีตัวพิมพ์ใหญ่ 1 ตัว',
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(_obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                          ),
                        ),
                        validator: _validatePassword,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirmPassword,
                        obscureText: _obscure,
                        decoration: _decoration(
                            'ยืนยันรหัสผ่าน', Icons.verified_user_outlined),
                        validator: (value) => value == _password.text
                            ? null
                            : 'รหัสผ่านไม่ตรงกัน',
                      ),
                      const SizedBox(height: 22),
                      PrimaryButton(
                        label: _busy ? 'กำลังสร้างบัญชี...' : 'สมัครสมาชิก',
                        onPressed: _busy ? null : _createAccount,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('มีบัญชีแล้ว? '),
                          TextButton(
                            onPressed: _busy ? null : () => Navigator.of(context).pop(),
                            child: const Text('กลับไปเข้าสู่ระบบ'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
