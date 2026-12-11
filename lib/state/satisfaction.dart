import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/survey.dart';

FirebaseFirestore get _db => FirebaseFirestore.instance;

Future<List<String>> loadQuestions() async {
  try {
    final data = (await _db.collection('config').doc('survey').get()).data();
    final list = [...?(data?['questions'] as List?)?.whereType<String>()];
    return list.isEmpty ? defaultQuestions : list;
  } catch (_) {
    return defaultQuestions;
  }
}

Future<void> saveQuestions(List<String> questions) =>
    _db.collection('config').doc('survey').set({'questions': questions});

/// One answer sheet per account; sending again replaces it.
Future<void> sendAnswers(String uid, List<int> scores, String comment) =>
    _db.collection('satisfaction').doc(uid).set({
      'scores': scores,
      'comment': comment,
      'at': DateTime.now().toIso8601String(),
    });

/// Admins only.
Future<({List<List<int>> scores, List<String> comments})> loadAnswers() async {
  final found = await _db.collection('satisfaction').get();
  return (
    scores: [
      for (final d in found.docs)
        [
          for (final v in d.data()['scores'] as List? ?? const [])
            (v as num).toInt(),
        ],
    ],
    comments: [
      for (final d in found.docs)
        if ((d.data()['comment'] as String? ?? '').isNotEmpty)
          d.data()['comment'] as String,
    ],
  );
}
