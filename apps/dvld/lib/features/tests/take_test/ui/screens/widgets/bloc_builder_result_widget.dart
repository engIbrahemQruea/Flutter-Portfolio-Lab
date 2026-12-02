import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/tests/take_test/ui/logic/take_test_cubit/take_test_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlocBuilderResultRowWidget extends StatelessWidget {
  const BlocBuilderResultRowWidget({super.key});

  static const double _maxRadiosWidth = 260;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final cubit = context.read<TakeTestCubit>();

    return BlocBuilder<TakeTestCubit, TakeTestCubitState>(
      buildWhen: (previous, current) =>
          previous.selectedResultTest != current.selectedResultTest ||
          previous.isLucked != current.isLucked,
      builder: (context, state) {
        final isLocked = state.isLucked;

        return Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 8,
          spacing: 12,
          children: [
            Text(
              'Result:',
              style: AppTextStyles.bodyLarge(context).copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            IgnorePointer(
              ignoring: isLocked,
              child: RadioGroup<bool>(
                groupValue: state.selectedResultTest,
                onChanged: (value) {
                  if (value == null) return;
                  cubit.onChangeRadioOption(value);
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxRadiosWidth),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: RadioListTile<bool>(
                          value: true,
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Pass',
                            style: AppTextStyles.bodyMedium(
                              context,
                            ).copyWith(color: colorScheme.onSurface),
                          ),
                        ),
                      ),
                      Flexible(
                        child: RadioListTile<bool>(
                          value: false,
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            'Fail',
                            style: AppTextStyles.bodyMedium(
                              context,
                            ).copyWith(color: colorScheme.onSurface),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (isLocked)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '⚠️ Person already sat for this test, results are locked.',
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      fontWeight: FontWeight.w600,
                      color: semantic.warning,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
