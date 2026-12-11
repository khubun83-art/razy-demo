import 'data/lang.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'data/app_fonts.dart';

import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

import 'pages/app_loading_page.dart';
import 'pages/login_page.dart';
import 'state/device_language.dart';
import 'state/progress.dart';
import 'theme.dart';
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

const _accent = AppColors.accent;

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.firebaseReady});

  final Future<void> firebaseReady;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _progress = LearnerProgress();

  @override
  void initState() {
    super.initState();
    useDeviceLanguage(_progress);
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  ThemeData _theme(Brightness brightness) {
    final font = appFontById(_progress.font);
    final colors = brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: font.body,
      scaffoldBackgroundColor: colors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: _systemBars(brightness),
      ),
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: _accent,
            brightness: brightness,
            surface: colors.background,
            onSurface: colors.text,
          ).copyWith(
            primary: AppColors.accent,
            onPrimary: Colors.white,
            secondaryContainer: colors.surfaceHigh,
            onSecondaryContainer: colors.text,
          ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
      ),
    );
    // Titles and buttons keep the rounder Mitr; reading text is Sarabun.
    TextStyle? mitr(TextStyle? style) =>
        style?.copyWith(fontFamily: font.heading);
    final text = base.textTheme;
    return base.copyWith(
      textTheme: text.copyWith(
        displayLarge: mitr(text.displayLarge),
        displayMedium: mitr(text.displayMedium),
        displaySmall: mitr(text.displaySmall),
        headlineLarge: mitr(text.headlineLarge),
        headlineMedium: mitr(text.headlineMedium),
        headlineSmall: mitr(text.headlineSmall),
        titleLarge: mitr(text.titleLarge),
        labelLarge: mitr(text.labelLarge),
      ),
    );
  }

  SystemUiOverlayStyle _systemBars(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final icons = dark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: brightness,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: dark
          ? AppPalette.dark.surface
          : AppPalette.light.surface,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarContrastEnforced: false,
    );
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: _progress, builder: (context, _) => _app());

  Widget _app() => MaterialApp(
    title: 'razybot',
    debugShowCheckedModeBanner: false,
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: _systemBars(Theme.of(context).brightness),
      // Above the Navigator, so pushed lesson pages can read progress too.
      child: ProgressScope(
        progress: _progress,
        child: child ?? const SizedBox.shrink(),
      ),
    ),
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    themeMode: _progress.themeMode,
    home: WelcomePage(firebaseReady: widget.firebaseReady),
  );
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.firebaseReady});

  final Future<void> firebaseReady;

  @override
  Widget build(BuildContext context) {
    return MonoTone(
      child: Scaffold(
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
                        fontFamily: 'Mitr',
                        fontSize: 30,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      tr(
                        context,
                        'เรียนสร้าง Discord Bot\nทีละขั้น สนุกเหมือนเล่นเกม',
                        'Learn to build Discord bots\nstep by step, like a game',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFF8A8A8A),
                        fontSize: 14,
                        height: 1.55,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    const Spacer(flex: 2),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'th', label: Text('ไทย')),
                        ButtonSegment(value: 'en', label: Text('English')),
                      ],
                      showSelectedIcon: false,
                      selected: {ProgressScope.of(context).language},
                      onSelectionChanged: (v) =>
                          ProgressScope.read(context).setLanguage(v.first),
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: tr(context, 'เริ่มเลย', 'Get started'),
                      onPressed: () async {
                        final navigator = Navigator.of(context);
                        // What this screen shows is what the app uses.
                        final progress = ProgressScope.read(context);
                        progress.setLanguage(progress.language);
                        await firebaseReady;
                        // A learner who is still signed in skips the login page.
                        final signedIn =
                            Firebase.apps.isNotEmpty &&
                            FirebaseAuth.instance.currentUser != null;
                        navigator.push(
                          SmoothPageRoute(
                            signedIn
                                ? const AppLoadingPage()
                                : LoginPage(firebaseReady: firebaseReady),
                          ),
                        );
                      },
                    ),
                    if (constraints.maxHeight < 600) const SizedBox(height: 2),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
