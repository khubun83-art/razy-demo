import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

/// The event on offer: one winner, picked by the wheel.
class Raffle {
  const Raffle({
    required this.round,
    required this.title,
    required this.minXp,
    required this.drawn,
    this.cost = 30,
    this.choices = const [],
  });

  final int round;
  final String title;
  final int minXp;

  /// The single winner has been picked; no more entries.
  final bool drawn;

  /// Coins for one ticket.
  final int cost;

  /// Prizes a learner can ask for; empty means no choosing.
  final List<String> choices;
}

class RaffleEntry {
  const RaffleEntry(this.uid, this.name, this.xp, {this.choice = ''});

  final String uid;
  final String name;
  final int xp;

  /// The prize they asked for.
  final String choice;
}

/// A TrueMoney gift link, for paying the developer fee.
bool validGiftLink(String text) =>
    text.startsWith('https://gift.truemoney.com/');

abstract class RaffleStore {
  Future<Raffle?> current();
  Future<bool> entered(String uid, int round);
  Future<void> enter(int round, RaffleEntry entry);

  /// The prize code, when [uid] won [round].
  Future<String?> prize(String uid, int round);

  /// What the code is worth. Null when wrong or already taken by another.
  Future<String?> redeem(String code, String uid);

  /// The admin's announcement on the home page.
  Future<String> news();

  // Admins only; the database rules enforce it.
  Future<List<RaffleEntry>> entries(int round);
  Future<void> start(String title, int cost, List<String> choices);
  Future<String> draw(Raffle raffle, RaffleEntry winner, String reward);
  Future<String> createCode(String reward);
  Future<void> setNews(String text);
}

/// Hard to guess, easy to type.
String newPrizeCode() {
  const letters = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  return List.generate(
    10,
    (_) => letters[random.nextInt(letters.length)],
  ).join();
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
      cost: (data['cost'] as num?)?.toInt() ?? 30,
      choices: [...?(data['choices'] as List?)?.whereType<String>()],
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
        'xp': entry.xp,
        'choice': entry.choice,
      });

  @override
  Future<String?> prize(String uid, int round) async {
    final data = (await _db.collection('raffleWins').doc(uid).get()).data();
    return data?['round'] == round ? data!['code'] as String? : null;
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
          (d.data()['xp'] as num?)?.toInt() ?? 0,
          choice: d.data()['choice'] as String? ?? '',
        ),
    ];
  }

  @override
  Future<void> start(String title, int cost, List<String> choices) async {
    final last = await current();
    await _doc.set({
      'round': (last?.round ?? 0) + 1,
      'title': title,
      'minXp': 0,
      'cost': cost,
      'choices': choices,
      'drawn': false,
    });
  }

  DocumentReference<Map<String, dynamic>> _code(String code) =>
      _db.collection('prizeCodes').doc(code);

  @override
  Future<String> draw(Raffle raffle, RaffleEntry winner, String reward) async {
    final code = newPrizeCode();
    // All together, so there is never a second winner or a lost prize.
    final batch = _db.batch()
      ..set(_code(code), {'reward': reward, 'claimedBy': ''})
      ..set(_db.collection('raffleWins').doc(winner.uid), {
        'round': raffle.round,
        'code': code,
      })
      ..update(_doc, {'drawn': true});
    await batch.commit();
    return code;
  }

  @override
  Future<String> createCode(String reward) async {
    final code = newPrizeCode();
    await _code(code).set({'reward': reward, 'claimedBy': ''});
    return code;
  }

  @override
  Future<String?> redeem(String code, String uid) async {
    try {
      final data = (await _code(code).get()).data();
      if (data == null) return null;
      if (data['claimedBy'] == '') {
        await _code(code).update({'claimedBy': uid});
      } else if (data['claimedBy'] != uid) {
        return null;
      }
      return data['reward'] as String?;
    } on FirebaseException catch (e) {
      // Another learner took it first.
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  DocumentReference<Map<String, dynamic>> get _news =>
      _db.collection('config').doc('news');

  @override
  Future<String> news() async =>
      (await _news.get()).data()?['text'] as String? ?? '';

  @override
  Future<void> setNews(String text) => _news.set({'text': text});
}
