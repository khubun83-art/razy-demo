import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

import 'pages/login_page.dart';
import 'state/progress.dart';
import 'widgets/primary_button.dart';
import 'widgets/smooth_page_route.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Start Firebase setup without holding the first Flutter frame. The app can
  // render its welcome screen while the native Firebase services initialize.
  final firebaseReady = _initializeFirebase();
  runApp(MyApp(firebaseReady: firebaseReady));
}

Future<void> _initializeFirebase() async {
  try {
    await Firebase.initializeApp();
  } catch (error, stackTrace) {
    // A missing Android google-services.json can surface as PlatformException,
    // so catch initialization failures broadly and keep the UI available.
    debugPrint('Firebase is not configured: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}

const _navy = Color(0xFF1E293B);
const _muted = Color(0xFF8490A3);
const _purple = Color(0xFF8D36F2);

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.firebaseReady});

  final Future<void> firebaseReady;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _progress = LearnerProgress();

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'razybot',
    debugShowCheckedModeBanner: false,
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarColor: _navy,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
      ),
      // Above the Navigator, so pushed lesson pages can read progress too.
      child: ProgressScope(
        progress: _progress,
        child: child ?? const SizedBox.shrink(),
      ),
    ),
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'Mitr',
      scaffoldBackgroundColor: _navy,
      appBarTheme: const AppBarTheme(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemStatusBarContrastEnforced: false,
        ),
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: _purple,
        brightness: Brightness.dark,
      ),
    ),
    home: WelcomePage(firebaseReady: widget.firebaseReady),
  );
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.firebaseReady});

  final Future<void> firebaseReady;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(28, 12, 28, 24),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  Expanded(
                    flex: 9,
                    child: Image.asset(
                      'image/Friendly blue-purple robot on transparency.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'razybot',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 23,
                      height: 1.55,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'เรียนสร้าง Discord Bot\nทีละขั้น สนุกเหมือนเล่นเกม',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _muted,
                      fontSize: 14,
                      height: 1.55,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  const Spacer(flex: 2),
                  PrimaryButton(
                    label: 'Get Started',
                    onPressed: () => Navigator.of(context).push(
                      SmoothPageRoute(LoginPage(firebaseReady: firebaseReady)),
                    ),
                  ),
                  if (constraints.maxHeight < 600) const SizedBox(height: 2),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
