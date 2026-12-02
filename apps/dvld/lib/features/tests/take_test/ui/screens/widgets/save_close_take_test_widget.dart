import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/tests/take_test/ui/logic/take_test_cubit/take_test_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SaveCloseTakeTestWidget extends StatelessWidget {
  const SaveCloseTakeTestWidget({super.key});

  Future<void> _onSavePressed(BuildContext context, Color confirmColor) async {
    final result = await AppDialogs.showConfirmation(
      context: context,
      title: 'Confirm Save',
      confirmText: 'Yes',
      cancelText: 'No',
      confirmColor: confirmColor,
      message: 'Are you sure you want to save the test?',
    );

    if (result case true when context.mounted) {
      await context.read<TakeTestCubit>().saveTakeTest();
    }
  }

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    final isLocked = context.select<TakeTestCubit, bool>(
      (cubit) => cubit.state.isLucked,
    );

    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 10,
      runSpacing: 8,
      children: [
        AppButton.icon(
          label: 'Close',
          icon: Icon(Icons.close, size: 20, color: semantic.error),
          onPressed: () => context.pop(),
        ),
        AppButton.custom(
          label: 'Save',
          icon: Icon(Icons.save, size: 20, color: semantic.success),
          onPressed: isLocked
              ? null
              : () => _onSavePressed(context, semantic.success),
        ),
      ],
    );
  }
}
