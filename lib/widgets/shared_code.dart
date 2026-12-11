import 'package:flutter/material.dart';

/// Shows a developer's code before it is trusted. True to go on.
Future<bool> reviewCode(
  BuildContext context,
  String title,
  String code, {
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'โค้ดนี้เขียนโดยคนอื่น และจะใช้ Token บอทของคุณ อ่านก่อนรัน',
              ),
              const SizedBox(height: 12),
              SelectableText(
                code,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ปิด'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
