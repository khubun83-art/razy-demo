import 'package:flutter/material.dart';

/// One or more role names; the value is them joined with commas.
class RoleListField extends StatefulWidget {
  const RoleListField({
    super.key,
    required this.label,
    required this.initial,
    required this.onChanged,
  });

  final String label;
  final String initial;
  final ValueChanged<String> onChanged;

  @override
  State<RoleListField> createState() => _RoleListFieldState();
}

class _RoleListFieldState extends State<RoleListField> {
  late final _roles = [
    for (final name in widget.initial.split(','))
      TextEditingController(text: name),
  ];

  @override
  void dispose() {
    for (final c in _roles) {
      c.dispose();
    }
    super.dispose();
  }

  void _send() => widget.onChanged(
    [
      for (final c in _roles)
        if (c.text.trim().isNotEmpty) c.text.trim(),
    ].join(','),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (i, controller) in _roles.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextField(
            key: ValueKey('${widget.label}-$i'),
            controller: controller,
            onChanged: (_) => _send(),
            decoration: InputDecoration(
              labelText: '${widget.label} ${_roles.length > 1 ? i + 1 : ''}',
              suffixIcon: _roles.length < 2
                  ? null
                  : IconButton(
                      tooltip: 'เอายศนี้ออก',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        setState(() => _roles.removeAt(i).dispose());
                        _send();
                      },
                    ),
            ),
          ),
        ),
      if (_roles.length < 10)
        TextButton.icon(
          onPressed: () => setState(() => _roles.add(TextEditingController())),
          icon: const Icon(Icons.add_rounded),
          label: Text('เพิ่ม${widget.label.replaceFirst('ชื่อ', '')}'),
        ),
    ],
  );
}
