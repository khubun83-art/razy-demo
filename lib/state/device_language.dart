import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'progress.dart';

/// Keeps the picked language in a small file, apart from any account.
Future<void> useDeviceLanguage(LearnerProgress progress) async {
  try {
    final folder = await getApplicationSupportDirectory();
    final file = File('${folder.path}/language');
    if (await file.exists()) {
      progress.setLanguage((await file.readAsString()).trim());
    }
    progress.rememberLanguage = (code) {
      file.writeAsString(code).ignore();
    };
  } catch (_) {
    // No storage (tests): the pick lasts until the app closes.
  }
}
