import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/applications/replace_license/ui/logic/replace_license_screen_cubit/replace_license_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SaveCloseButtonReplaceLicenseWidget extends StatelessWidget {
  const SaveCloseButtonReplaceLicenseWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final replaceCubit = context.read<ReplaceLicenseCubit>();

    return BlocBuilder<ReplaceLicenseCubit, ReplaceLicenseCubitState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final isLoading = state is ReplaceLicenseCubitLoading;
        final isSuccess = state is ReplaceLicenseCubitSuccess;

        final bool canReplace = switch (state) {
          ReplaceLicenseCubitLoaded(:final canReplace) =>
            canReplace && !isLoading && !isSuccess,
          _ => false,
        };

        final bool canShowHistory = switch (state) {
          ReplaceLicenseCubitLoaded(:final showLicenseInfoHistory) =>
            showLicenseInfoHistory,
          ReplaceLicenseCubitSuccess() => true,
          _ => false,
        };

        final int? newLicenseId = switch (state) {
          ReplaceLicenseCubitSuccess(:final replaceLicenseResult) =>
            replaceLicenseResult.newLicenseId,
          _ => null,
        };

        final bool canShowNewLicenseInfo =
            newLicenseId != null && newLicenseId > 0;

        return Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: canShowNewLicenseInfo
                      ? () => context.pushNamed<bool>(
                          DRoutes.showLicenseInfoScreen,
                          queryParameters: {
                            'localDrLiApplicationId': '0',
                            'licenseId': newLicenseId.toString(),
                          },
                        )
                      : null,
                  child: const Text('Show New License Info'),
                ),
                TextButton(
                  onPressed: canShowHistory
                      ? () {
                          AppDialogs.showWarning(
                            context: context,
                            title: 'Note',
                            message: 'Under Development',
                            buttonText: 'OK',
                          );
                        }
                      : null,
                  child: const Text('Show License History'),
                ),
              ],
            ),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppButton.icon(
                  label: 'Close',
                  icon: Icon(
                    Icons.close,
                    size: 20,
                    color: semantic.error,
                  ),
                  onPressed: () {
                    if (!isLoading && context.canPop()) {
                      context.pop(isSuccess);
                    }
                  },
                ),
                horizontalSpace(2),
                AppButton.custom(
                  label: 'Issue Replacement',
                  loading: isLoading,
                  icon: Icon(
                    Icons.save,
                    size: 20,
                    color: colorScheme.onPrimary,
                  ),
                  onPressed: canReplace
                      ? () async {
                          final confirm = await AppDialogs.showConfirmation(
                            context: context,
                            title: 'Confirmation',
                            confirmText: 'Yes',
                            cancelText: 'No',
                            icon: Icon(
                              Icons.warning_amber_rounded,
                              color: semantic.error,
                            ),
                            message:
                                'Are you sure you want to replace this license?',
                          );
                          if (confirm != true || !context.mounted) return;
                          replaceCubit.issueReplacement();
                        }
                      : null,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}