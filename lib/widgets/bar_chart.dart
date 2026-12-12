import 'package:flutter/material.dart';

import '../utils/helpers/context_ext.dart';

class BarData {
  const BarData(this.label, this.value);
  final String label;
  final double value;
}

/// Lightweight animated vertical bar chart (no chart package needed).
class SimpleBarChart extends StatelessWidget {
  const SimpleBarChart({
    super.key,
    required this.bars,
    this.height = 170,
    this.color,
    this.valueSuffix = '',
  });

  final List<BarData> bars;
  final double height;
  final Color? color;
  final String valueSuffix;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final maxV = bars.fold<double>(0, (m, b) => b.value > m ? b.value : m);
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final b in bars)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '${b.value % 1 == 0 ? b.value.toInt() : b.value.toStringAsFixed(1)}$valueSuffix',
                      maxLines: 1,
                      style: context.text.labelSmall?.copyWith(
                        color: c.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(
                            begin: 0,
                            end: maxV == 0 ? 0 : b.value / maxV,
                          ),
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeOutCubic,
                          builder: (_, t, _) => FractionallySizedBox(
                            heightFactor: 0.02 + 0.98 * t,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: color == null
                                    ? LinearGradient(
                                        begin: Alignment.bottomCenter,
                                        end: Alignment.topCenter,
                                        colors: [
                                          c.gradientEnd,
                                          c.gradientStart,
                                        ],
                                      )
                                    : null,
                                color: color,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      b.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelSmall?.copyWith(
                        color: c.textMuted,
                      ),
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

/// Horizontal bars with labels, e.g. "Top places by favourites".
class HorizontalBars extends StatelessWidget {
  const HorizontalBars({super.key, required this.bars, this.valueSuffix = ''});
  final List<BarData> bars;
  final String valueSuffix;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final maxV = bars.fold<double>(0, (m, b) => b.value > m ? b.value : m);
    return Column(
      children: [
        for (final b in bars)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        b.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: c.textPrimary),
                      ),
                    ),
                    Text(
                      '${b.value % 1 == 0 ? b.value.toInt() : b.value.toStringAsFixed(1)}$valueSuffix',
                      style: TextStyle(
                        color: c.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: maxV == 0 ? 0 : b.value / maxV,
                    minHeight: 8,
                    backgroundColor: c.cardAlt,
                    color: c.primary,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
