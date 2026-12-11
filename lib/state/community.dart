import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/blocks.dart';

/// Ways to pay the developer fee.
const payMethods = {
  'angpao': 'อั่งเปา TrueMoney',
  'promptpay': 'พร้อมเพย์',
  'bank': 'โอนธนาคาร',
};
const devPrice = '49 บาท';

class DevApplication {
  const DevApplication({
    required this.uid,
    required this.name,
    required this.account,
    required this.method,
    required this.proof,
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

  /// The gift link, or when and from whom a transfer was made.
  final String proof;
  final String contact;
  final int age;

  /// What they want to build.
  final String about;

  /// pending, approved or rejected.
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

  // Admins only; the database rules enforce it.
  Future<void> setPayment(String text);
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
        method: d['method'] as String? ?? 'angpao',
        contact: d['contact'] as String? ?? '',
        age: (d['age'] as num?)?.toInt() ?? 0,
        about: d['about'] as String? ?? '',
        proof: d['proof'] as String? ?? '',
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
    'method': a.method,
    'proof': a.proof,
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
    final found = await _apps.where('status', isEqualTo: 'pending').get();
    return [for (final d in found.docs) _application(d.id, d.data())];
  }

  @override
  Future<void> decide(String uid, bool approve) => _apps.doc(uid).update({
    'status': approve ? 'approved' : 'rejected',
    if (approve) 'key': newDevKey(),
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
