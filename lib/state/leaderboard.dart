import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../pages/leaderboard_page.dart';

CollectionReference<Map<String, dynamic>> get _board =>
    FirebaseFirestore.instance.collection('leaderboard');

/// Shares the signed-in learner's name and XP with the ranking.
Future<void> publishRank(String uid, int xp, String? avatar) async {
  final name = FirebaseAuth.instance.currentUser?.displayName ?? '';
  try {
    await _board.doc(uid).set({
      'name': name.length > 30 ? name.substring(0, 30) : name,
      'xp': xp,
      'avatar': ?avatar,
    });
  } catch (error) {
    debugPrint('Could not publish rank: $error');
  }
}

Future<void> removeRank(String uid) async {
  try {
    await _board.doc(uid).delete();
  } catch (error) {
    debugPrint('Could not remove rank: $error');
  }
}

Future<List<Rank>> topRanks() async {
  final result = await _board.orderBy('xp', descending: true).limit(50).get();
  return [
    for (final doc in result.docs)
      Rank(
        doc.id,
        doc.data()['name'] as String? ?? '',
        (doc.data()['xp'] as num?)?.toInt() ?? 0,
        doc.data()['avatar'] as String?,
      ),
  ];
}
