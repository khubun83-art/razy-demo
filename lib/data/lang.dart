import 'package:flutter/widgets.dart';

import '../state/progress.dart';

/// Picks the Thai or English text by the learner's language setting.
String tr(BuildContext context, String th, String en) {
  final progress = context
      .dependOnInheritedWidgetOfExactType<ProgressScope>()
      ?.notifier;
  return progress?.language == 'en' ? en : th;
}
