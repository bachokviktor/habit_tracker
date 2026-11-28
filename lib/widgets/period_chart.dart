import 'dart:math';

import 'package:flutter/material.dart';

class PeriodValue {
  final String label;
  final int value;

  const PeriodValue(this.label, this.value);
}

class PeriodChart extends StatelessWidget {
  final List<PeriodValue> values;
  final int target;
  final Color color;
  final double height;

  const PeriodChart({
    super.key,
    required this.values,
    required this.target,
    required this.color,
    this.height = 160,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = values
        .fold<int>(target, (m, v) => max(m, v.value))
        .toDouble();
    final targetY = height * (1 - target / maxValue);
    return Column(
      children: [
        SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: targetY,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(height: 1.5, color: Colors.black26),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        'target $target',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.black45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 48),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final v in values)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${v.value}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              TweenAnimationBuilder<double>(
                                tween: Tween(
                                  end: (height - 18) * v.value / maxValue,
                                ),
                                duration: const Duration(milliseconds: 700),
                                curve: Curves.easeOutCubic,
                                builder: (context, h, _) => Container(
                                  height: h,
                                  decoration: BoxDecoration(
                                    color: v.value >= target
                                        ? color
                                        : color.withValues(alpha: 0.35),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(right: 48),
          child: Row(
            children: [
              for (final v in values)
                Expanded(
                  child: Text(
                    v.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
