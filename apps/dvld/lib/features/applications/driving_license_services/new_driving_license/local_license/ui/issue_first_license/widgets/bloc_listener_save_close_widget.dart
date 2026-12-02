import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/issue_first_license/logic/issue_first_license_cubit/issue_first_license_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BlocListenerSaveCloseWidget extends StatelessWidget {
  const BlocListenerSaveCloseWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return BlocListener<IssueFirstLicenseCubit, IssueFirstLicenseCubitState>(
      listenWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType,
      listener: (context, state) {
        if (state is! IssueFirstLicenseCubitLoading) {
          AppDialogs.dismiss(context);
        }

        switch (state) {
          case IssueFirstLicenseCubitLoading():
            AppDialogs.showLoading(
              context: context,
              message: 'Saving Processing, please wait ...',
            );
          case IssueFirstLicenseCubitSuccess(:final licenseId):
            AppDialogs.showSuccess(
              context: context,
              title: 'Success',
              buttonText: 'OK',
              message: 'Successfully Saved Operation $licenseId',
              onPressed: () {
                AppDialogs.dismiss(context);
                if (context.canPop()) {
                  context.pop(true);
                }
              },
            );
          case IssueFirstLicenseCubitFailure(:final errorMessage):
            AppDialogs.showFailure(
              context: context,
              title: 'Error',
              buttonText: 'Try Again',
              message: errorMessage,
            );
          case _:
            break;
        }
      },
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: 16,
        runSpacing: 10,
        children: [
          AppButton.icon(
            label: 'Close',
            icon: Icon(Icons.close, size: 20, color: semantic.error),
            onPressed: () {
              if (context.canPop()) {
                context.pop(false);
              }
            },
          ),
          AppButton.custom(
            label: 'Save',
            icon: Icon(Icons.save, size: 20, color: colorScheme.onPrimary),
            onPressed: () => context
                .read<IssueFirstLicenseCubit>()
                .submitIssueFirstLicense(),
          ),
        ],
      ),
    );
  }
}
