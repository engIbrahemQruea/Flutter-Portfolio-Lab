import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/manage_users/presentation/logic/add_update_user_screen_cubit/add_update_user_form_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SaveCloseButton extends StatelessWidget {
  const SaveCloseButton({super.key});

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final cubit = context.read<AddUpdateUserFormCubit>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          AppButton.custom(
            label: 'Close',
            icon: Icon(Icons.close, color: semantic.error, size: 22),
            onPressed: () {
              if (context.canPop()) {
                context.pop(false);
              }
            },
          ),
          horizontalSpace(16),
          BlocConsumer<AddUpdateUserFormCubit, AddUpdateUserFormCubitState>(
            listenWhen: (previous, current) =>
                previous.saveButtonStatus != current.saveButtonStatus,
            listener: (context, state) {
              if (state.saveButtonStatus.isSuccess) {
                final actionText = state.isEditMode ? 'updated' : 'added';
                final userName = state.userName.value ?? '';

                AppDialogs.showSuccess(
                  context: context,
                  message: 'User "$userName" $actionText successfully',
                  onPressed: () {
                    if (context.mounted && context.canPop()) {
                      context.pop(true);
                    }
                  },
                );
              } else if (state.saveButtonStatus.isFailure) {
                AppDialogs.showFailure(
                  context: context,
                  message:
                      state.saveButtonStatus.errorMessage ??
                      'Something went wrong',
                );
              }
            },
            buildWhen: (previous, current) =>
                previous.isFormValid != current.isFormValid ||
                previous.saveButtonStatus != current.saveButtonStatus,
            builder: (context, state) {
              final isLoading = state.saveButtonStatus.isLoading;
              final canSave = state.isFormValid && !isLoading;

              return AppButton.custom(
                label: 'Save',
                icon: Icon(Icons.save, color: semantic.success, size: 22),
                loading: isLoading,
                onPressed: canSave
                    ? () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        cubit.onPressSaveButton();
                      }
                    : null,
              );
            },
          ),
        ],
      ),
    );
  }
}
