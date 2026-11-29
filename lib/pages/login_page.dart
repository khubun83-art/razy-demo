import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'app_shell.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.firebaseReady});

  final Future<void> firebaseReady;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _registering = false;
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

  void _openHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(SmoothPageRoute(const AppShell()));
  }

  void _toggleMode() {
    if (_busy) return;
    setState(() {
      _registering = !_registering;
      _formKey.currentState?.reset();
    });
  }

  Future<bool> _ensureFirebase() async {
    await widget.firebaseReady;
    if (Firebase.apps.isNotEmpty) return true;
    _showMessage('ยังไม่ได้ตั้งค่า Firebase สำหรับระบบล็อกอิน');
    return false;
  }

  Future<void> _submitEmail() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    try {
      if (!await _ensureFirebase()) return;
      final auth = FirebaseAuth.instance;
      if (_registering) {
        final result = await auth.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        await result.user?.updateDisplayName(_name.text.trim());
      } else {
        await auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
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
      if (idToken == null)
        throw FirebaseAuthException(code: 'missing-google-token');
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
        prefixIcon: Icon(icon, color: const Color(0xFF8490A3)),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFF29364A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final isRegistering = _registering;
    return Scaffold(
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
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, .08),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Column(
                        key: ValueKey(isRegistering),
                        children: [
                          Icon(
                            isRegistering
                                ? Icons.person_add_alt_1_rounded
                                : Icons.lock_open_rounded,
                            size: 52,
                            color: const Color(0xFFD8A4FF),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            isRegistering
                                ? 'สร้างบัญชีใหม่'
                                : 'ยินดีต้อนรับกลับ',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isRegistering
                                ? 'สมัครสมาชิกเพื่อเริ่มวางแผนอาชีพของคุณ'
                                : 'เข้าสู่ระบบเพื่อไปต่อในเส้นทางของคุณ',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Color(0xFFB7C1D1),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: _busy ? null : _toggleMode,
                      child: Text(
                        isRegistering
                            ? 'มีบัญชีแล้ว? เข้าสู่ระบบ'
                            : 'ยังไม่มีบัญชี? สมัครสมาชิก',
                      ),
                    ),
                    const SizedBox(height: 12),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOutCubic,
                      alignment: Alignment.topCenter,
                      child: isRegistering
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: TextFormField(
                                controller: _name,
                                textCapitalization: TextCapitalization.words,
                                decoration: _decoration(
                                  'ชื่อที่ใช้แสดง',
                                  Icons.person_outline,
                                ),
                                validator: (value) =>
                                    !_registering ||
                                        (value != null &&
                                            value.trim().isNotEmpty)
                                    ? null
                                    : 'กรุณากรอกชื่อ',
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _decoration('Email', Icons.mail_outline),
                      validator: (value) =>
                          value != null &&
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
                        'Password',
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
                      validator: (value) => value != null && value.length >= 8
                          ? null
                          : 'รหัสผ่านต้องมีอย่างน้อย 8 ตัวอักษร',
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOutCubic,
                      alignment: Alignment.topCenter,
                      child: isRegistering
                          ? Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: TextFormField(
                                controller: _confirmPassword,
                                obscureText: _obscure,
                                decoration: _decoration(
                                  'ยืนยันรหัสผ่าน',
                                  Icons.verified_user_outlined,
                                ),
                                validator: (value) =>
                                    !_registering || value == _password.text
                                    ? null
                                    : 'รหัสผ่านไม่ตรงกัน',
                              ),
                            )
                          : Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _busy ? null : _sendPasswordReset,
                                child: const Text('ลืมรหัสผ่าน?'),
                              ),
                            ),
                    ),
                    const SizedBox(height: 18),
                    PrimaryButton(
                      label: _busy
                          ? (isRegistering
                                ? 'กำลังสร้างบัญชี...'
                                : 'กำลังเข้าสู่ระบบ...')
                          : (isRegistering ? 'สมัครสมาชิก' : 'เข้าสู่ระบบ'),
                      onPressed: _busy ? null : _submitEmail,
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _openHome,
                      icon: const Icon(Icons.play_circle_outline_rounded),
                      label: const Text('ลองดูหน้าหลักตัวอย่าง'),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            isRegistering
                                ? 'หรือสมัครด้วย'
                                : 'หรือเข้าสู่ระบบด้วย',
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _signInGoogle,
                      icon: const Text(
                        'G',
                        style: TextStyle(
                          color: Color(0xFF4285F4),
                          fontSize: 18,
                        ),
                      ),
                      label: const Text('Google'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _signInFacebook,
                      icon: const Icon(
                        Icons.facebook,
                        color: Color(0xFF1877F2),
                      ),
                      label: const Text('Facebook'),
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
}
