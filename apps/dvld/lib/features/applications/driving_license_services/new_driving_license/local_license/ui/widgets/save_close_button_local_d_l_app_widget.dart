import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/logic/add_update_local_driving_license_application_screen/add_update_local_dr_li_application_screen_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SaveCloseButtonLocalDLAppWidget extends StatelessWidget {
  const SaveCloseButtonLocalDLAppWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final appCubit = context.read<AddUpdateLocalDrLiApplicationScreenCubit>();

    return BlocConsumer<
      AddUpdateLocalDrLiApplicationScreenCubit,
      AddUpdateLocalDrLiApplicationScreenCubitState
    >(
      listenWhen: (previous, current) =>
          previous.saveButtonStatus.saveStatus !=
          current.saveButtonStatus.saveStatus,
      buildWhen: (previous, current) =>
          previous.isSaveButtonEnabled != current.isSaveButtonEnabled ||
          previous.hasPersonSelectedId != current.hasPersonSelectedId ||
          previous.saveButtonStatus.saveStatus !=
              current.saveButtonStatus.saveStatus,
      listener: (context, state) {
        final status = state.saveButtonStatus.saveStatus;

        if (status.isLoading) {
          AppDialogs.showLoading(
            context: context,
            message: 'Saving processing, please wait...',
          );
          return;
        }

        if (status.isSuccess) {
          AppDialogs.dismiss(context);
          AppDialogs.showSuccess(
            context: context,
            title: 'Success',
            buttonText: 'OK',
            message: 'Successfully saved operation',
            onPressed: () {
              if (context.mounted && context.canPop()) {
                context.pop(true);
              }
            },
          );
          return;
        }

        if (status.isFailure) {
          AppDialogs.dismiss(context);
          AppDialogs.showFailure(
            context: context,
            title: 'Error',
            buttonText: 'Try Again',
            message:
                state.saveButtonStatus.errorMessage ??
                'Something went wrong, please try again',
          );
        }
      },
      builder: (context, state) {
        final bool isSaving = state.saveButtonStatus.saveStatus.isLoading;
        final bool canSave =
            state.isSaveButtonEnabled && state.hasPersonSelectedId && !isSaving;

        return Wrap(
          alignment: WrapAlignment.end,
          spacing: 16,
          runSpacing: 10,
          children: [
            AppButton.custom(
              label: 'Close',
              icon: Icon(Icons.close, size: 20, color: semantic.error),
              onPressed: () {
                if (!isSaving && context.canPop()) {
                  context.pop(false);
                }
              },
            ),
            AppButton.custom(
              label: 'Save',
              loading: isSaving,
              icon: Icon(Icons.save, size: 20, color: semantic.success),
              onPressed: canSave
                  ? () async {
                      await appCubit.onPressSaveButton();
                    }
                  : null,
            ),
          ],
        );
      },
    );
  }
}
