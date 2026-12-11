import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/blocks.dart';

/// Ways to pay the developer fee.
const payMethods = {'promptpay': 'พร้อมเพย์', 'truemoney': 'TrueMoney Wallet'};

class DevApplication {
  const DevApplication({
    required this.uid,
    required this.name,
    required this.account,
    this.method = '',
    this.slip = '',
    this.slipRef = '',
    this.slipQr = false,
    this.note = '',
    this.contact = '',
    this.age = 0,
    this.about = '',
    this.status = 'pending',
    this.key = '',
  });

  final String uid;
  final String name;
  final String account;
  final String method;

  /// The slip picture, base64; its reference and whether it had a QR code.
  final String slip;
  final String slipRef;
  final bool slipQr;

  /// Why the admin sent the slip back.
  final String note;
  final String contact;
  final int age;

  /// What they want to build.
  final String about;

  /// pending, accepted (to pay), paid, approved or rejected.
  final String status;

  /// Given on approval; the developer types it into the Discord bot.
  final String key;
}

class SharedTemplate {
  const SharedTemplate({
    required this.id,
    required this.title,
    required this.author,
    required this.blocks,
    required this.approved,
    this.code = '',
  });

  final String id;
  final String title;
  final String author;
  final List<TriggerBlock> blocks;
  final bool approved;

  /// Set when the developer wrote Python instead of blocks.
  final String code;
}

String newDevKey() {
  const letters = 'abcdefghjkmnpqrstuvwxyz23456789';
  final random = Random.secure();
  return 'rz-${List.generate(24, (_) => letters[random.nextInt(letters.length)]).join()}';
}

abstract class CommunityStore {
  Future<DevApplication?> application(String uid);
  Future<void> apply(DevApplication application);
  Future<void> submit(
    String uid,
    String author,
    String title,
    List<TriggerBlock> blocks, {
    String code = '',
  });
  Future<List<SharedTemplate>> approvedTemplates();

  /// Where to send money, set by the admin.
  Future<String> payment();

  /// The admin's payment QR pictures, base64, by method.
  Future<Map<String, String>> payQr();

  /// Sends the slip. Throws when this slip was already used.
  Future<void> pay(
    String uid,
    String method,
    String slip,
    String slipRef,
    bool slipQr,
  );

  // Admins only; the database rules enforce it.
  Future<void> setPayment(String text);
  Future<void> setPayQr(String method, String image);
  Future<void> confirmPayment(String uid);
  Future<void> refuseSlip(String uid, String note);
  Future<List<DevApplication>> applications();
  Future<void> decide(String uid, bool approve);
  Future<List<String>> approvedKeys();
  Future<List<SharedTemplate>> waitingTemplates();
  Future<void> decideTemplate(String id, bool approve);
}

class FirestoreCommunity implements CommunityStore {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _apps =>
      _db.collection('devApplications');
  CollectionReference<Map<String, dynamic>> get _shared =>
      _db.collection('sharedTemplates');

  DevApplication _application(String uid, Map<String, dynamic> d) =>
      DevApplication(
        uid: uid,
        name: d['name'] as String? ?? '',
        account: d['account'] as String? ?? '',
        method: d['method'] as String? ?? '',
        contact: d['contact'] as String? ?? '',
        age: (d['age'] as num?)?.toInt() ?? 0,
        about: d['about'] as String? ?? '',
        slip: d['slip'] as String? ?? '',
        slipRef: d['slipRef'] as String? ?? '',
        slipQr: d['slipQr'] == true,
        note: d['note'] as String? ?? '',
        status: d['status'] as String? ?? 'pending',
        key: d['key'] as String? ?? '',
      );

  @override
  Future<DevApplication?> application(String uid) async {
    final data = (await _apps.doc(uid).get()).data();
    return data == null ? null : _application(uid, data);
  }

  @override
  Future<void> apply(DevApplication a) => _apps.doc(a.uid).set({
    'name': a.name,
    'account': a.account,
    'contact': a.contact,
    'age': a.age,
    'about': a.about,
    'status': 'pending',
    'at': DateTime.now().toIso8601String(),
  });

  @override
  Future<void> submit(
    String uid,
    String author,
    String title,
    List<TriggerBlock> blocks, {
    String code = '',
  }) => _shared.add({
    'uid': uid,
    'author': author,
    'title': title,
    'blocks': blocksToJson(blocks),
    if (code.isNotEmpty) 'code': code,
    'status': 'pending',
  });

  Future<List<SharedTemplate>> _templates(String status) async {
    final found = await _shared
        .where('status', isEqualTo: status)
        .limit(50)
        .get();
    return [
      for (final d in found.docs)
        SharedTemplate(
          id: d.id,
          title: d.data()['title'] as String? ?? '',
          author: d.data()['author'] as String? ?? '',
          blocks: blocksFromJson(d.data()['blocks']),
          approved: status == 'approved',
          code: d.data()['code'] as String? ?? '',
        ),
    ];
  }

  @override
  Future<List<SharedTemplate>> approvedTemplates() => _templates('approved');

  @override
  Future<List<SharedTemplate>> waitingTemplates() => _templates('pending');

  DocumentReference<Map<String, dynamic>> get _qr =>
      _db.collection('config').doc('payQr');

  @override
  Future<Map<String, String>> payQr() async => {
    for (final e in ((await _qr.get()).data() ?? const {}).entries)
      if (e.value is String) e.key: e.value as String,
  };

  @override
  Future<void> setPayQr(String method, String image) =>
      _qr.set({method: image}, SetOptions(merge: true));

  @override
  Future<void> pay(
    String uid,
    String method,
    String slip,
    String slipRef,
    bool slipQr,
  ) {
    // Creating the used-slip record fails if someone already has it.
    final batch = _db.batch()
      ..set(_db.collection('usedSlips').doc(slipRef), {'uid': uid})
      ..update(_apps.doc(uid), {
        'status': 'paid',
        'method': method,
        'slip': slip,
        'slipRef': slipRef,
        'slipQr': slipQr,
        'note': '',
        'paidAt': DateTime.now().toIso8601String(),
      });
    return batch.commit();
  }

  @override
  Future<void> confirmPayment(String uid) =>
      _apps.doc(uid).update({'status': 'approved', 'key': newDevKey()});

  @override
  Future<void> refuseSlip(String uid, String note) async {
    final ref = (await _apps.doc(uid).get()).data()?['slipRef'];
    final batch = _db.batch()
      ..update(_apps.doc(uid), {
        'status': 'accepted',
        'note': note,
        'slip': '',
      });
    // A slip refused by mistake can be sent again.
    if (ref is String && ref.isNotEmpty) {
      batch.delete(_db.collection('usedSlips').doc(ref));
    }
    await batch.commit();
  }

  @override
  Future<String> payment() async =>
      (await _db.collection('config').doc('payment').get()).data()?['text']
          as String? ??
      '';

  @override
  Future<void> setPayment(String text) =>
      _db.collection('config').doc('payment').set({'text': text});

  @override
  Future<List<DevApplication>> applications() async {
    final found = await _apps
        .where('status', whereIn: ['pending', 'paid'])
        .get();
    return [for (final d in found.docs) _application(d.id, d.data())];
  }

  @override
  Future<void> decide(String uid, bool approve) => _apps.doc(uid).update({
    // Accepted applicants pay next; the key comes after the slip.
    'status': approve ? 'accepted' : 'rejected',
  });

  @override
  Future<List<String>> approvedKeys() async {
    final found = await _apps.where('status', isEqualTo: 'approved').get();
    return [
      for (final d in found.docs)
        if (d.data()['key'] case final String key) key,
    ];
  }

  @override
  Future<void> decideTemplate(String id, bool approve) =>
      _shared.doc(id).update({'status': approve ? 'approved' : 'rejected'});
}
