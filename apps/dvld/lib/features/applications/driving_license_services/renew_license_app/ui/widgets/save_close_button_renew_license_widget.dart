import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/applications/driving_license_services/renew_license_app/ui/logic/renew_license_app_cubit/renew_license_app_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SaveCloseButtonRenewLicenseWidget extends StatelessWidget {
  const SaveCloseButtonRenewLicenseWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final renewCubit = context.read<RenewLicenseAppCubit>();

    return BlocBuilder<RenewLicenseAppCubit, RenewLicenseAppCubitState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final isLoading = state is RenewLicenseAppCubitLoading;
        final isSuccess = state is RenewLicenseAppCubitSuccess;

        final bool canRenew = switch (state) {
          RenewLicenseAppCubitLoaded(:final canRenew) =>
            canRenew && !isLoading && !isSuccess,
          _ => false,
        };

        final bool canShowHistory = switch (state) {
          RenewLicenseAppCubitLoaded(:final showLicenseInfoHistory) =>
            showLicenseInfoHistory,
          RenewLicenseAppCubitSuccess() => true,
          _ => false,
        };

        final int? targetLicenseId = switch (state) {
          RenewLicenseAppCubitSuccess(:final renewLicensePrevious) =>
            renewLicensePrevious.renewLicenseEntity.licenseEntity.licenseID,
          RenewLicenseAppCubitLoaded(
            :final showLicenseInfo,
            :final renewLicenseEntity,
          ) =>
            showLicenseInfo ? renewLicenseEntity.licenseEntity.licenseID : null,
          _ => null,
        };

        final bool canShowNewLicenseInfo =
            targetLicenseId != null && targetLicenseId > 0;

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
                            'licenseId': targetLicenseId.toString(),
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
                  icon: Icon(Icons.close, size: 20, color: semantic.error),
                  onPressed: () {
                    if (!isLoading && context.canPop()) {
                      context.pop(isSuccess);
                    }
                  },
                ),
                horizontalSpace(2),
                AppButton.custom(
                  label: 'Renew License',
                  loading: isLoading,
                  icon: Icon(
                    Icons.save,
                    size: 20,
                    color: colorScheme.onPrimary,
                  ),
                  onPressed: canRenew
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
                                'Are you sure you want to renew this license?',
                          );
                          if (confirm != true || !context.mounted) return;

                          renewCubit.renewLicense('');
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
