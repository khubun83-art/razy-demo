import 'package:flutter/material.dart';

import '../data/lang.dart';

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
              Text(
                tr(
                  context,
                  'โค้ดนี้เขียนโดยคนอื่น และจะใช้ Token บอทของคุณ อ่านก่อนรัน',
                  'This code was written by someone else and will use your bot token. Read it before running.',
                ),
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
            child: Text(tr(context, 'ปิด', 'Close')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
