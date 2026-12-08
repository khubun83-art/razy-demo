import 'package:flutter/material.dart';

import '../theme.dart';

/// Raised button that sinks when pressed.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final tone = Theme.of(context).extension<ButtonTone>();
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onPressed,
        child: SizedBox(
          width: double.infinity,
          height: 58,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            margin: EdgeInsets.only(top: _down ? 5 : 0, bottom: _down ? 0 : 5),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: enabled
                  ? tone?.face ?? AppColors.purple
                  : context.colors.surfaceHigh,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                if (enabled && !_down)
                  BoxShadow(
                    color: tone?.edge ?? AppColors.purpleDark,
                    offset: const Offset(0, 5),
                  ),
              ],
            ),
            child: Text(
              widget.label,
              style: TextStyle(
                color: enabled
                    ? tone?.label ?? Colors.white
                    : context.colors.muted,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
