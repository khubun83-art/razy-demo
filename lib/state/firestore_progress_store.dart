import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'progress.dart';

/// Keeps one learner's progress in `users/{uid}`.
class FirestoreProgressStore implements ProgressStore {
  FirestoreProgressStore(String uid)
    : _doc = FirebaseFirestore.instance.collection('users').doc(uid);

  final DocumentReference<Map<String, dynamic>> _doc;

  @override
  Future<Map<String, dynamic>?> load() async => (await _doc.get()).data();

  @override
  Future<void> save(Map<String, dynamic> data) async {
    try {
      await _doc.set(data);
    } catch (error) {
      debugPrint('Could not save progress: $error');
    }
  }

  @override
  Future<void> clear() => _doc.delete();
}
