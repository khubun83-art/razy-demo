import 'package:flutter/material.dart';

import '../state/fingerprint.dart';

/// Asks for the token password; null when cancelled.
Future<String?> askTokenPassword(BuildContext context) {
  var text = '';
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('ใส่รหัสผ่านของ Token'),
      content: TextField(
        key: const ValueKey('token-unlock'),
        autofocus: true,
        obscureText: true,
        onChanged: (v) => text = v,
        onSubmitted: (v) => Navigator.of(context).pop(v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ยกเลิก'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(text),
          child: const Text('ปลดล็อก'),
        ),
      ],
    ),
  );
}

/// Fingerprint first when switched on, otherwise the password.
Future<String?> unlockTokens(BuildContext context) async {
  final scanned = await fingerprint.password();
  if (scanned != null) return scanned;
  if (!context.mounted) return null;
  return askTokenPassword(context);
}

/// Which saved token to use; no question when there is only one.
Future<String?> pickToken(BuildContext context, List<String> names) async {
  if (names.length == 1) return names.single;
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final name in names)
            ListTile(
              leading: const Icon(Icons.smart_toy_rounded),
              title: Text(name),
              onTap: () => Navigator.of(context).pop(name),
            ),
        ],
      ),
    ),
  );
}
