import 'package:cloud_firestore/cloud_firestore.dart';

CollectionReference<Map<String, dynamic>> get _bans =>
    FirebaseFirestore.instance.collection('banned');

Future<bool> isBanned(String uid) async {
  try {
    return (await _bans.doc(uid).get()).exists;
  } catch (_) {
    return false;
  }
}

Future<void> setBanned(String uid, bool banned, {String name = ''}) =>
    banned ? _bans.doc(uid).set({'name': name}) : _bans.doc(uid).delete();

/// Admins only: everyone in the ranking, plus anyone already banned.
Future<List<({String uid, String name, bool banned})>> accounts() async {
  final banned = await _bans.get();
  final ranked = await FirebaseFirestore.instance
      .collection('leaderboard')
      .orderBy('xp', descending: true)
      .limit(200)
      .get();
  final out = [
    for (final d in banned.docs)
      (uid: d.id, name: d.data()['name'] as String? ?? d.id, banned: true),
  ];
  final seen = {for (final a in out) a.uid};
  for (final d in ranked.docs) {
    if (seen.contains(d.id)) continue;
    out.add((
      uid: d.id,
      name: d.data()['name'] as String? ?? '',
      banned: false,
    ));
  }
  return out;
}
