import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/password.dart';
import '../data/lang.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'app_loading_page.dart';

/// What to tell the learner when Firebase refuses a new account.
String registerError(String code, {bool english = false}) =>
    code == 'email-already-in-use'
    ? english
          ? 'This email has an account. Use Google or reset the password'
          : 'อีเมลนี้มีบัญชีแล้ว ลองเข้าด้วย Google หรือกดลืมรหัสผ่านในหน้าเข้าสู่ระบบ'
    : english
    ? 'Sign-up failed ($code)'
    : 'สมัครสมาชิกไม่สำเร็จ ($code)';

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

  Future<void> _createAccount() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    final english = ProgressScope.read(context).language == 'en';
    String say(String th, String en) => english ? en : th;
    try {
      await widget.firebaseReady;
      if (Firebase.apps.isEmpty) {
        _showMessage(
          say(
            'ยังไม่ได้ตั้งค่า Firebase สำหรับระบบสมัครสมาชิก',
            'Sign-up is not set up yet',
          ),
        );
        return;
      }
      final result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
      await result.user?.updateDisplayName(_name.text.trim());
      // A verified password stays usable after signing in with Google.
      var sent = true;
      try {
        await result.user?.sendEmailVerification();
      } on FirebaseAuthException {
        sent = false;
      }
      if (!mounted) return;
      _showMessage(
        sent
            ? say(
                'ส่งลิงก์ยืนยันไปที่อีเมลแล้ว กดยืนยันก่อนใช้ปุ่ม Google',
                'Check your email and confirm before using Google',
              )
            : say(
                'สมัครแล้ว แต่ส่งอีเมลยืนยันไม่สำเร็จ',
                'Signed up, but the confirmation email failed',
              ),
      );
      Navigator.of(context).pushAndRemoveUntil(
        SmoothPageRoute(const AppLoadingPage()),
        (route) => false,
      );
    } on FirebaseAuthException catch (error) {
      _showMessage(registerError(error.code, english: english));
    } catch (error) {
      _showMessage(
        say('สมัครสมาชิกไม่สำเร็จ: $error', 'Sign-up failed: $error'),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _decoration(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, color: const Color(0xFF8A8A8A)),
    filled: true,
    fillColor: Theme.of(context).inputDecorationTheme.fillColor,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
  );

  @override
  Widget build(BuildContext context) =>
      MonoTone(child: Builder(builder: _page));

  Widget _page(BuildContext context) => Scaffold(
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
                  const Icon(
                    Icons.person_add_alt_1_rounded,
                    size: 52,
                    color: Color(0xFF8A8A8A),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    tr(context, 'สร้างบัญชีใหม่', 'Create an account'),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      context,
                      'สมัครเพื่อบันทึกความคืบหน้าการเรียน',
                      'Save your learning progress',
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF8A8A8A), fontSize: 13),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: _decoration(
                      tr(context, 'ชื่อที่ใช้แสดง', 'Display name'),
                      Icons.person_outline,
                    ),
                    validator: (value) =>
                        value != null && value.trim().isNotEmpty
                        ? null
                        : tr(context, 'กรุณากรอกชื่อ', 'Enter your name'),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _decoration(
                      tr(context, 'อีเมล', 'Email'),
                      Icons.mail_outline,
                    ),
                    validator: (value) =>
                        value != null &&
                            RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(value.trim())
                        ? null
                        : tr(
                            context,
                            'กรุณากรอกอีเมลให้ถูกต้อง',
                            'Enter a valid email',
                          ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _password,
                    obscureText: _obscure,
                    decoration:
                        _decoration(
                          tr(context, 'รหัสผ่าน', 'Password'),
                          Icons.key_outlined,
                        ).copyWith(
                          helperText: tr(
                            context,
                            'อย่างน้อย 8 ตัวอักษร และมีตัวพิมพ์ใหญ่ 1 ตัว',
                            'At least 8 characters with one capital letter',
                          ),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                    validator: validateNewPassword,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _confirmPassword,
                    obscureText: _obscure,
                    decoration: _decoration(
                      tr(context, 'ยืนยันรหัสผ่าน', 'Confirm password'),
                      Icons.verified_user_outlined,
                    ),
                    validator: (value) => value == _password.text
                        ? null
                        : tr(
                            context,
                            'รหัสผ่านไม่ตรงกัน',
                            'Passwords do not match',
                          ),
                  ),
                  const SizedBox(height: 22),
                  PrimaryButton(
                    label: _busy
                        ? tr(
                            context,
                            'กำลังสร้างบัญชี...',
                            'Creating account...',
                          )
                        : tr(context, 'สมัครสมาชิก', 'Sign up'),
                    onPressed: _busy ? null : _createAccount,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(tr(context, 'มีบัญชีแล้ว? ', 'Have an account? ')),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: Text(
                          tr(context, 'กลับไปเข้าสู่ระบบ', 'Back to sign in'),
                        ),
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
