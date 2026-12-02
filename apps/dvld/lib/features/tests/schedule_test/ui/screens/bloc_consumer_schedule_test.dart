// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_constraints.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_info_entity.dart';
import 'package:dvld/features/tests/schedule_test/ui/logic/schedule_test/schedule_test_cubit.dart';
import 'package:dvld/features/tests/schedule_test/ui/screens/schedule_test_info.dart';
import 'package:dvld/features/tests/schedule_test/ui/screens/widgets/retake_test_info.dart';
import 'package:dvld/features/tests/schedule_test/ui/screens/widgets/schedule_test_save_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlocConsumerScheduleTest extends StatelessWidget {
  const BlocConsumerScheduleTest({super.key});

  Future<void> _onSuccess(BuildContext context, String message) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    await messenger
        .showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(milliseconds: 900),
          ),
        )
        .closed;

    if (!context.mounted) return;
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return BlocConsumer<ScheduleTestCubit, ScheduleTestCubitState>(
      listenWhen: (previous, current) =>
          previous is! ScheduleTestSuccess && current is ScheduleTestSuccess,
      listener: (context, state) {
        if (state case ScheduleTestSuccess(:final message)) {
          _onSuccess(context, message);
        }
      },
      builder: (context, state) {
        return switch (state) {
          ScheduleTestInitial() ||
          ScheduleTestLoading() ||
          ScheduleTestSubmitting() => const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          ),
          ScheduleTestFailure(:final errorMessage) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            child: Center(
              child: Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyLarge(
                  context,
                ).copyWith(color: semantic.error),
              ),
            ),
          ),
          ScheduleTestSuccess(:final message) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
            child: Center(
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyLarge(context).copyWith(
                  color: semantic.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          ScheduleTestLoaded(:final info) => _buildForm(
            context,
            info,
            colorScheme,
            semantic,
          ),
        };
      },
    );
  }
}

Widget _buildForm(
  BuildContext context,
  ScheduleTestInfoEntity info,
  ColorScheme colorScheme,
  AppSemanticColors semantic,
) {
  return Column(
    spacing: 12,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (info.constraint.blockingMessage case final message?)
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: semantic.error.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: semantic.error.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 20,
                color: semantic.error,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    color: semantic.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ScheduleTestInfo(info: info),
      RetakeTestInfo(info: info),
      ScheduleTestSaveButton(info: info),
    ],
  );
}
