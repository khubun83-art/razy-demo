import 'package:cloud_firestore/cloud_firestore.dart';

/// What the admin can change without a new version of the app.
class AppConfig {
  const AppConfig({
    this.email = 'aichao.cn.co@gmail.com',
    this.communityTh = 'https://discord.gg/aBrfF5Grt',
    this.communityEn = 'https://discord.gg/YUJ2YAFE4',
    this.download = 'https://github.com/khubun83-art/razy-demo/releases/latest/download/razybot.apk',
    this.devPrice = '49 บาท',
    this.welcomeBonus = 30,
  });

  final String email;
  final String communityTh;
  final String communityEn;
  final String download;
  final String devPrice;
  final int welcomeBonus;

  Map<String, dynamic> toMap() => {
    'email': email,
    'communityTh': communityTh,
    'communityEn': communityEn,
    'download': download,
    'devPrice': devPrice,
    'welcomeBonus': welcomeBonus,
  };

  /// Missing or unsafe values fall back to the built-in ones.
  factory AppConfig.fromMap(Map<String, dynamic> map) {
    const base = AppConfig();
    String text(String key, String other) {
      final value = map[key];
      return value is String && value.trim().isNotEmpty ? value.trim() : other;
    }

    String link(String key, String other) {
      final value = text(key, other);
      return value.startsWith('https://') ? value : other;
    }

    return AppConfig(
      email: text('email', base.email),
      communityTh: link('communityTh', base.communityTh),
      communityEn: link('communityEn', base.communityEn),
      download: link('download', base.download),
      devPrice: text('devPrice', base.devPrice),
      welcomeBonus:
          (map['welcomeBonus'] as num?)?.toInt().clamp(0, 500) ??
          base.welcomeBonus,
    );
  }
}

/// The values in use; the built-in ones until the database answers.
AppConfig appConfig = const AppConfig();

DocumentReference<Map<String, dynamic>> get _doc =>
    FirebaseFirestore.instance.collection('config').doc('app');

Future<void> loadAppConfig() async {
  try {
    final data = (await _doc.get()).data();
    if (data != null) appConfig = AppConfig.fromMap(data);
  } catch (_) {
    // Offline or rules not published: keep what we have.
  }
}

Future<void> saveAppConfig(AppConfig config) async {
  await _doc.set(config.toMap());
  appConfig = config;
}
