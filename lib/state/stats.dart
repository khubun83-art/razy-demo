import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/admin_stats.dart';

final _db = FirebaseFirestore.instance;

/// Shares anonymous numbers about a learner for the admin's summary.
Future<void> publishStats(String uid, Map<String, dynamic> stats) async {
  try {
    await _db.collection('stats').doc(uid).set(stats);
  } catch (error) {
    debugPrint('Could not publish stats: $error');
  }
}

/// Whether the signed-in learner may read everyone's numbers. The rules decide
/// who that is, so this simply tries a read and sees whether it is allowed.
Future<bool> isAdmin(String uid) async {
  try {
    await _db.collection('stats').limit(1).get();
    return true;
  } catch (_) {
    return false;
  }
}

Future<AdminStats> loadAdminStats() async {
  final learners = await _db.collection('stats').get();
  final surveys = await _db.collection('surveys').get();
  return AdminStats.from(
    [for (final d in learners.docs) d.data()],
    [for (final d in surveys.docs) d.data()],
    DateTime.now(),
  );
}

Future<void> submitSurvey(
  String uid,
  int rating,
  String kind,
  String comment,
) => _db.collection('surveys').doc(uid).set({
  'rating': rating,
  'kind': kind,
  'comment': comment.length > 300 ? comment.substring(0, 300) : comment,
  'at': DateTime.now().toIso8601String(),
});
