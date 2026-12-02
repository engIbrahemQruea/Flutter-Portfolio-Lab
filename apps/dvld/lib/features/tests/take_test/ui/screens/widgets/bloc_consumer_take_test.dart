import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/tests/take_test/ui/logic/take_test_cubit/take_test_cubit.dart';
import 'package:dvld/features/tests/take_test/ui/screens/widgets/save_close_take_test_widget.dart';
import 'package:dvld/features/tests/take_test/ui/screens/widgets/scheduled_test_info_card.dart';
import 'package:dvld/features/tests/take_test/ui/screens/widgets/take_test_info.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlocConsumerTakeTest extends StatelessWidget {
  const BlocConsumerTakeTest({super.key});

  void _onStateChanged(BuildContext context, TakeTestCubitState state) {
    if (state.takeTestStatus.isSuccess) {
      AppDialogs.dismiss(context);
      AppDialogs.showSuccess(
        context: context,
        title: 'Success',
        message: 'Test saved successfully',
        buttonText: 'OK',
        onPressed: () {
          context.pop();
          if (context.mounted) {
            context.pop(true);
          }
        },
      );
      return;
    }

    if (state.takeTestStatus.isFailure) {
      AppDialogs.dismiss(context);
      AppDialogs.showFailure(
        context: context,
        title: 'Error',
        message: state.errorMessage ?? 'Failed to save test',
        buttonText: 'OK',
        onPressed: () => context.pop(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return BlocConsumer<TakeTestCubit, TakeTestCubitState>(
      listenWhen: (previous, current) =>
          previous.takeTestStatus != current.takeTestStatus ||
          previous.errorMessage != current.errorMessage,
      listener: _onStateChanged,
      buildWhen: (previous, current) =>
          previous.takeTestStatus != current.takeTestStatus ||
          previous.takeTestInfoEntity != current.takeTestInfoEntity ||
          previous.errorMessage != current.errorMessage,
      builder: (context, state) {
        if (state.takeTestStatus.isLoading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.takeTestStatus.isFailure &&
            state.takeTestInfoEntity == null) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            child: Center(
              child: Text(
                state.errorMessage ?? 'Failed to load test information',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyLarge(
                  context,
                ).copyWith(color: semantic.error),
              ),
            ),
          );
        }

        final takeTestInfo = state.takeTestInfoEntity;
        if (takeTestInfo == null) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            child: Center(
              child: Text(
                'No test information available',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyLarge(
                  context,
                ).copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            ScheduledTestInfoCard(takeTestInfo: takeTestInfo),
            const TakeTestInfo(),
            const SaveCloseTakeTestWidget(),
          ],
        );
      },
    );
  }
}
