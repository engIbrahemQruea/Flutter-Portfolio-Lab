import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:flutter/material.dart';

class TestsProgressBar extends StatelessWidget {
  const TestsProgressBar({
    super.key,
    required this.passed,
    required this.total,
  });

  final int passed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    final int safeTotal = total < 0 ? 0 : total;
    final int safePassed = passed.clamp(0, safeTotal);
    final bool allPassed = safeTotal > 0 && safePassed >= safeTotal;

    final String statusText = allPassed
        ? 'Complete ✓ ($safePassed From $safeTotal)'
        : '$safePassed From $safeTotal';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pass Tests Count',
              style: AppTextStyles.bodySmall(
                context,
              ).copyWith(color: colorScheme.onSurfaceVariant),
            ),
            Text(
              statusText,
              style: AppTextStyles.labelMedium(context).copyWith(
                fontWeight: FontWeight.w700,
                color: allPassed
                    ? semantic.success
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (safeTotal > 0)
          Row(
            children: List.generate(safeTotal, (index) {
              final bool isDone = index < safePassed;
              final bool isLast = index == safeTotal - 1;

              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 6,
                  margin: EdgeInsetsDirectional.only(end: isLast ? 0 : 6),
                  decoration: BoxDecoration(
                    color: isDone
                        ? semantic.success
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          )
        else
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
