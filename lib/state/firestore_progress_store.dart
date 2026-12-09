import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/admin_stats.dart';
import '../data/avatar_image.dart';
import 'leaderboard.dart';
import 'progress.dart';
import 'stats.dart';

/// Keeps one learner's progress in `users/{uid}`.
class FirestoreProgressStore implements ProgressStore {
  FirestoreProgressStore(this.uid)
    : _doc = FirebaseFirestore.instance.collection('users').doc(uid);

  final String uid;
  final DocumentReference<Map<String, dynamic>> _doc;

  @override
  Future<Map<String, dynamic>?> load() async => (await _doc.get()).data();

  @override
  Future<void> save(Map<String, dynamic> data) async {
    try {
      await _doc.set(data);
      if (data['showInRanking'] == false) {
        await removeRank(uid);
      } else {
        await publishRank(
          uid,
          (data['xp'] as num?)?.toInt() ?? 0,
          rankAvatar(data['avatar'] as String?),
        );
      }
      await publishStats(uid, statsFrom(data));
    } catch (error) {
      debugPrint('Could not save progress: $error');
    }
  }

  @override
  Future<void> clear() async {
    await _doc.delete();
    await removeRank(uid);
  }
}
