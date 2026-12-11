import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../data/lang.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'app_loading_page.dart';
import 'register_page.dart';

const _localTestUsername = 'learner';
const _localTestEmail = 'learner@example.com';
const _localTestPassword = 'BotStudy1';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.firebaseReady});

  final Future<void> firebaseReady;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _openHome() {
    if (!mounted) return;
    Navigator.of(context)
        .pushReplacement(SmoothPageRoute(const AppLoadingPage()));
  }

  Future<bool> _ensureFirebase() async {
    await widget.firebaseReady;
    if (Firebase.apps.isNotEmpty) return true;
    _showMessage('ยังไม่ได้ตั้งค่า Firebase สำหรับระบบล็อกอิน');
    return false;
  }

  Future<void> _signInEmail() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      await widget.firebaseReady;
      final identifier = _email.text.trim();
      if (Firebase.apps.isEmpty) {
        final matchesTestAccount =
            (identifier.toLowerCase() == _localTestUsername ||
                identifier.toLowerCase() == _localTestEmail) &&
            _password.text == _localTestPassword;
        if (matchesTestAccount) {
          _openHome();
        } else {
          _showMessage(
            'บัญชีทดสอบ: learner หรือ learner@example.com / รหัสผ่าน BotStudy1',
          );
        }
        return;
      }
      if (!identifier.contains('@')) {
        _showMessage('ล็อกอินด้วยชื่อผู้ใช้จะใช้ได้เมื่อเชื่อมระบบบัญชีแล้ว');
        return;
      }
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: identifier,
        password: _password.text,
      );
      _openHome();
    } on FirebaseAuthException catch (error) {
      _showMessage('เข้าสู่ระบบไม่สำเร็จ (${error.code})');
    } catch (error) {
      _showMessage('เข้าสู่ระบบไม่สำเร็จ: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendPasswordReset() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      _showMessage('กรอกอีเมลก่อน แล้วแตะลืมรหัสผ่านอีกครั้ง');
      return;
    }
    setState(() => _busy = true);
    try {
      if (!await _ensureFirebase()) return;
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      _showMessage('ส่งลิงก์รีเซ็ตรหัสผ่านไปที่ $email แล้ว');
    } on FirebaseAuthException catch (error) {
      _showMessage('ส่งลิงก์ไม่สำเร็จ (${error.code})');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInGoogle() async {
    setState(() => _busy = true);
    try {
      if (!await _ensureFirebase()) return;
      await GoogleSignIn.instance.initialize();
      final user = await GoogleSignIn.instance.authenticate();
      final idToken = user.authentication.idToken;
      if (idToken == null) {
        throw FirebaseAuthException(code: 'missing-google-token');
      }
      await FirebaseAuth.instance.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
      _openHome();
    } on FirebaseAuthException catch (error) {
      _showMessage('Google login ไม่สำเร็จ (${error.code})');
    } catch (error) {
      _showMessage('Google login ไม่สำเร็จ: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _decoration(String label, IconData icon, {Widget? suffix}) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF8A8A8A)),
        suffixIcon: suffix,
        filled: true,
        fillColor: Theme.of(context).inputDecorationTheme.fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      );

  @override
  Widget build(BuildContext context) =>
      MonoTone(child: Builder(builder: _page));

  Widget _page(BuildContext context) => Scaffold(
    appBar: AppBar(leading: const BackButton()),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Image.asset(
                        'image/Friendly blue-purple robot on transparency.png',
                        height: 84,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr(
                        context,
                        'เรียนสร้าง Discord Bot',
                        'Learn to build Discord bots',
                      ),
                      style: const TextStyle(
                        fontFamily: 'Mitr',
                        fontSize: 28,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // The quickest way in comes first.
                    SizedBox(
                      height: 52,
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _signInGoogle,
                        icon: const Text(
                          'G',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        label: Text(
                          tr(
                            context,
                            'เข้าด้วย Google',
                            'Continue with Google',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(tr(context, 'หรือใช้อีเมล', 'or email')),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: _decoration(
                        tr(context, 'อีเมล', 'Email'),
                        Icons.mail_outline_rounded,
                      ),
                      validator: (value) =>
                          value != null && value.trim().isNotEmpty
                          ? null
                          : tr(context, 'กรอกอีเมลก่อน', 'Enter your email'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) {
                        if (!_busy) _signInEmail();
                      },
                      decoration: _decoration(
                        tr(context, 'รหัสผ่าน', 'Password'),
                        Icons.key_outlined,
                        suffix: IconButton(
                          tooltip: tr(context, 'แสดงรหัสผ่าน', 'Show password'),
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) => value != null && value.isNotEmpty
                          ? null
                          : tr(context, 'กรอกรหัสผ่านก่อน', 'Enter a password'),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _busy ? null : _sendPasswordReset,
                        child: Text(
                          tr(context, 'ลืมรหัสผ่าน?', 'Forgot password?'),
                        ),
                      ),
                    ),
                    if (Firebase.apps.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                          'บัญชีทดสอบ: learner หรือ learner@example.com\nรหัสผ่าน: BotStudy1',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF8A8A8A),
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                    PrimaryButton(
                      label: _busy
                          ? tr(context, 'กำลังเข้าสู่ระบบ...', 'Signing in...')
                          : tr(context, 'เข้าสู่ระบบ', 'Sign in'),
                      onPressed: _busy ? null : _signInEmail,
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).push(
                              SmoothPageRoute(
                                RegisterPage(
                                  firebaseReady: widget.firebaseReady,
                                ),
                              ),
                            ),
                      child: Text(
                        tr(
                          context,
                          'ยังไม่มีบัญชี? สมัครสมาชิก',
                          'New here? Create an account',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
