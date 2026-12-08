import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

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

  Future<void> _signInFacebook() async {
    setState(() => _busy = true);
    try {
      if (!await _ensureFirebase()) return;
      final result = await FacebookAuth.instance.login(permissions: ['email']);
      if (result.status != LoginStatus.success || result.accessToken == null) {
        if (result.status != LoginStatus.cancelled) {
          _showMessage('Facebook login ไม่สำเร็จ');
        }
        return;
      }
      final token = result.accessToken!;
      final credential = token is LimitedToken
          ? OAuthProvider('facebook.com')
                .credential(idToken: token.tokenString, rawNonce: token.nonce)
          : FacebookAuthProvider.credential(token.tokenString);
      await FirebaseAuth.instance.signInWithCredential(credential);
      _openHome();
    } on FirebaseAuthException catch (error) {
      _showMessage('Facebook login ไม่สำเร็จ (${error.code})');
    } catch (error) {
      _showMessage('Facebook login ไม่สำเร็จ: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _decoration(String hint, IconData icon, {Widget? suffix}) =>
      InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: const Color(0xFF8A8A8A)),
        suffixIcon: suffix,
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
                  Image.asset(
                    'image/Friendly blue-purple robot on transparency.png',
                    height: 96,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'เรียนสร้าง Discord Bot',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'เริ่มเรียน Python และ discord.py ไปด้วยกัน',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF8A8A8A), fontSize: 13),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _decoration(
                      'ชื่อผู้ใช้หรืออีเมล',
                      Icons.person_outline,
                    ),
                    validator: (value) =>
                        value != null && value.trim().isNotEmpty
                        ? null
                        : 'กรุณากรอกชื่อผู้ใช้หรืออีเมล',
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _password,
                    obscureText: _obscure,
                    decoration: _decoration(
                      'รหัสผ่าน',
                      Icons.key_outlined,
                      suffix: IconButton(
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
                        : 'กรุณากรอกรหัสผ่าน',
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _busy ? null : _sendPasswordReset,
                      child: const Text('ลืมรหัสผ่าน?'),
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
                    label: _busy ? 'กำลังเข้าสู่ระบบ...' : 'เข้าสู่ระบบ',
                    onPressed: _busy ? null : _signInEmail,
                  ),
                  const SizedBox(height: 18),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('เข้าสู่ระบบด้วย'),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _signInGoogle,
                    icon: const Text('G', style: TextStyle(fontSize: 18)),
                    label: const Text('Google'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _busy ? null : _signInFacebook,
                    icon: const Icon(Icons.facebook),
                    label: const Text('Facebook'),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('ยังไม่มีบัญชี? '),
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
                        child: const Text('สมัครสมาชิก'),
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
