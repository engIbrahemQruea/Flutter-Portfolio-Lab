import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/forms/enums.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/manage_users/presentation/logic/change_password_user_screen_cubit/cubit/change_password_user_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SaveCloseRowButtonWidget extends StatelessWidget {
  const SaveCloseRowButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final cubit = context.read<ChangePasswordUserCubit>();

    return BlocListener<ChangePasswordUserCubit, ChangePasswordUserCubitState>(
      listenWhen: (previous, current) =>
          previous.saveButtonChangePasswordStatus !=
          current.saveButtonChangePasswordStatus,
      listener: (context, state) {
        final saveState = state.saveButtonChangePasswordStatus;

        switch (saveState.saveStatus) {
          case RequestStatus.loading:
            AppDialogs.showLoading(context: context);
          case RequestStatus.failure:
            AppDialogs.dismiss(context);
            AppDialogs.showFailure(
              context: context,
              title: 'Error Saving Password',
              buttonText: 'Try Again',
              message: saveState.errorMessage ?? 'Something went wrong',
            );
            cubit.resetSavePasswordStatus();
          case RequestStatus.success:
            AppDialogs.dismiss(context);
            AppDialogs.showSuccess(
              context: context,
              title: 'Success',
              buttonText: 'OK',
              message: 'User password updated successfully',
              onPressed: () {
                cubit.resetSavePasswordStatus();
                if (context.canPop()) {
                  context.pop(true);
                }
              },
            );
          case RequestStatus.initial:
            break;
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            AppButton.icon(
              label: 'Close',
              icon: Icon(Icons.close, color: semantic.error, size: 22),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                }
              },
            ),
            const SizedBox(width: 16),
            AppButton.custom(
              label: 'Save',
              icon: Icon(Icons.save, color: semantic.success, size: 22),
              onPressed: cubit.onPressSaveButton,
            ),
          ],
        ),
      ),
    );
  }
}
