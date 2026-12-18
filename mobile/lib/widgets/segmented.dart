import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

class Segment<T> {
  const Segment(this.value, this.label);
  final T value;
  final String label;
}

/// Control segmentado con un indicador que se desliza al elegido.
class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
  });
  final List<Segment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final count = segments.length;
    final index = segments
        .indexWhere((s) => s.value == value)
        .clamp(0, count - 1);
    final x = count == 1 ? 0.0 : -1 + 2 * index / (count - 1);
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: Alignment(x, 0),
            duration: Motion.of(context, Motion.indicator),
            curve: Motion.spring,
            child: FractionallySizedBox(
              widthFactor: 1 / count,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceSelected,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final segment in segments)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: segment.value == value,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (segment.value == value) return;
                        HapticFeedback.selectionClick();
                        onChanged(segment.value);
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: Motion.of(context, Motion.tab),
                          style: TextStyle(
                            fontFamily: AppFonts.body,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: segment.value == value
                                ? AppColors.text
                                : AppColors.textMuted,
                          ),
                          child: Text(
                            segment.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
