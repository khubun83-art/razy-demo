import 'package:flutter/material.dart';

import '../theme.dart';

/// Thin vertical bars in one colour. Identity comes from the labels, and each
/// bar has its value above it and a tooltip.
class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.labels,
    required this.values,
    this.unit = '',
    this.height = 120,
  });

  final List<String> labels;
  final List<int> values;
  final String unit;
  final double height;

  @override
  Widget build(BuildContext context) {
    final top = values.fold(0, (a, b) => a > b ? a : b);
    final muted = TextStyle(color: context.colors.muted, fontSize: 11);
    return SizedBox(
      height: height + 40,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Tooltip(
                message: '${labels[i]}: ${values[i]} $unit'.trimRight(),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('${values[i]}', style: muted),
                    const SizedBox(height: 2),
                    Container(
                      width: 22,
                      // A zero still leaves a hairline, so the axis reads.
                      height: top == 0
                          ? 2
                          : (height * values[i] / top).clamp(2, height),
                      decoration: const BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      labels[i],
                      style: muted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
