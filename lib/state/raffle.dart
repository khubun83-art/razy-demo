import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

/// The one prize on offer.
class Raffle {
  const Raffle({
    required this.round,
    required this.title,
    required this.minXp,
    required this.drawn,
  });

  final int round;
  final String title;
  final int minXp;

  /// The single winner has been picked; no more entries.
  final bool drawn;
}

class RaffleEntry {
  const RaffleEntry(this.uid, this.name, this.phone, this.xp);

  final String uid;
  final String name;
  final String phone;
  final int xp;
}

/// A Thai mobile number, digits only.
bool validPhone(String text) => RegExp(r'^0[689]\d{8}$').hasMatch(text);

/// Only a TrueMoney gift link may be handed to a winner.
bool validGiftLink(String text) =>
    text.startsWith('https://gift.truemoney.com/');

abstract class RaffleStore {
  Future<Raffle?> current();
  Future<bool> entered(String uid, int round);
  Future<void> enter(int round, RaffleEntry entry);

  /// The gift link, when [uid] won [round].
  Future<String?> prize(String uid, int round);

  // Admins only; the database rules enforce it.
  Future<List<RaffleEntry>> entries(int round);
  Future<void> start(String title, int minXp);
  Future<RaffleEntry> draw(Raffle raffle, String link);
}

class FirestoreRaffle implements RaffleStore {
  final _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _doc =>
      _db.collection('raffle').doc('current');

  @override
  Future<Raffle?> current() async {
    final data = (await _doc.get()).data();
    if (data == null) return null;
    return Raffle(
      round: (data['round'] as num?)?.toInt() ?? 1,
      title: data['title'] as String? ?? '',
      minXp: (data['minXp'] as num?)?.toInt() ?? 0,
      drawn: data['drawn'] == true,
    );
  }

  @override
  Future<bool> entered(String uid, int round) async =>
      (await _db.collection('raffleEntries').doc(uid).get()).data()?['round'] ==
      round;

  @override
  Future<void> enter(int round, RaffleEntry entry) =>
      _db.collection('raffleEntries').doc(entry.uid).set({
        'round': round,
        'name': entry.name,
        'phone': entry.phone,
        'xp': entry.xp,
      });

  @override
  Future<String?> prize(String uid, int round) async {
    final data = (await _db.collection('raffleWins').doc(uid).get()).data();
    return data?['round'] == round ? data!['link'] as String? : null;
  }

  @override
  Future<List<RaffleEntry>> entries(int round) async {
    final found = await _db
        .collection('raffleEntries')
        .where('round', isEqualTo: round)
        .get();
    return [
      for (final d in found.docs)
        RaffleEntry(
          d.id,
          d.data()['name'] as String? ?? '',
          d.data()['phone'] as String? ?? '',
          (d.data()['xp'] as num?)?.toInt() ?? 0,
        ),
    ];
  }

  @override
  Future<void> start(String title, int minXp) async {
    final last = await current();
    await _doc.set({
      'round': (last?.round ?? 0) + 1,
      'title': title,
      'minXp': minXp,
      'drawn': false,
    });
  }

  @override
  Future<RaffleEntry> draw(Raffle raffle, String link) async {
    final all = await entries(raffle.round);
    final winner = all[Random.secure().nextInt(all.length)];
    // Both together, so there is never a second winner or a lost link.
    final batch = _db.batch()
      ..set(_db.collection('raffleWins').doc(winner.uid), {
        'round': raffle.round,
        'link': link,
      })
      ..update(_doc, {'drawn': true});
    await batch.commit();
    return winner;
  }
}
