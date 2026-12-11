import 'package:cloud_firestore/cloud_firestore.dart';

typedef Donation = ({String name, String method, String slip, String at});

/// Coffee money: a slip each, never the same slip twice.
class Donations {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Future<void> send(
    String uid,
    String name,
    String method,
    String slip,
    String slipRef,
  ) {
    final batch = _db.batch()
      ..set(_db.collection('usedSlips').doc(slipRef), {'uid': uid})
      ..set(_db.collection('donations').doc(slipRef), {
        'uid': uid,
        'name': name.length > 60 ? name.substring(0, 60) : name,
        'method': method,
        'slip': slip,
        'at': DateTime.now().toIso8601String(),
      });
    return batch.commit();
  }

  /// Admins only, newest first.
  Future<List<Donation>> all() async {
    final found = await _db
        .collection('donations')
        .orderBy('at', descending: true)
        .limit(100)
        .get();
    return [
      for (final d in found.docs)
        (
          name: d.data()['name'] as String? ?? '',
          method: d.data()['method'] as String? ?? '',
          slip: d.data()['slip'] as String? ?? '',
          at: d.data()['at'] as String? ?? '',
        ),
    ];
  }
}
