import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../data/courses.dart';
import '../theme.dart';

/// A certificate for finishing a course, which can be shared as a picture.
class CertificatePage extends StatefulWidget {
  const CertificatePage({
    super.key,
    required this.course,
    required this.name,
    this.date,
    this.share,
  });

  final Course course;
  final String name;
  final DateTime? date;

  /// Replaced in tests so nothing real is shared.
  final Future<void> Function(List<int> png, String text)? share;

  @override
  State<CertificatePage> createState() => _CertificatePageState();
}

class _CertificatePageState extends State<CertificatePage> {
  final _key = GlobalKey();
  bool _busy = false;

  static const _months = [
    'มกราคม',
    'กุมภาพันธ์',
    'มีนาคม',
    'เมษายน',
    'พฤษภาคม',
    'มิถุนายน',
    'กรกฎาคม',
    'สิงหาคม',
    'กันยายน',
    'ตุลาคม',
    'พฤศจิกายน',
    'ธันวาคม',
  ];

  String get _dateText {
    final d = widget.date ?? DateTime.now();
    return '${d.day} ${_months[d.month - 1]} ${d.year + 543}';
  }

  Future<void> _share() async {
    setState(() => _busy = true);
    try {
      final boundary =
          _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = data!.buffer.asUint8List();
      final text = 'ฉันเรียนจบคอร์ส ${widget.course.name} ใน razybot แล้ว!';
      final share = widget.share;
      if (share != null) {
        await share(bytes, text);
      } else {
        await SharePlus.instance.share(
          ShareParams(
            text: text,
            files: [
              XFile.fromData(
                bytes,
                mimeType: 'image/png',
                name: 'razybot-certificate.png',
              ),
            ],
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('แชร์ไม่สำเร็จ ลองใหม่อีกครั้ง')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ใบประกาศนียบัตร')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        RepaintBoundary(
          key: _key,
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: AppColors.brand,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 26),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBF0),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE0B000), width: 3),
              ),
              child: DefaultTextStyle.merge(
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF1F2340)),
                child: Column(
                  children: [
                    Image.asset(
                      'image/Friendly blue-purple robot on transparency.png',
                      width: 72,
                      height: 72,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'ใบประกาศนียบัตร',
                      style: TextStyle(fontFamily: 'Mitr', fontSize: 24),
                    ),
                    const SizedBox(height: 14),
                    const Text('มอบให้'),
                    const SizedBox(height: 6),
                    Text(
                      widget.name,
                      style: const TextStyle(
                        fontFamily: 'Mitr',
                        fontSize: 26,
                        color: AppColors.accentDark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'เรียนจบคอร์ส',
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: .7),
                      ),
                    ),
                    Text(
                      '${widget.course.name} · ${widget.course.library}',
                      style: const TextStyle(fontFamily: 'Mitr', fontSize: 18),
                    ),
                    Text('${widget.course.lessons.length} บทเรียน'),
                    const SizedBox(height: 16),
                    Text(
                      _dateText,
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: .7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text('razybot', style: TextStyle(fontFamily: 'Mitr')),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _busy ? null : _share,
          icon: const Icon(Icons.ios_share_rounded),
          label: const Text('แชร์เป็นรูปภาพ'),
        ),
      ],
    ),
  );
}
