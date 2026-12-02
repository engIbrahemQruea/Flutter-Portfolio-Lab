import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/extensions_x/extensions_x.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/core/widgets/info_tile_widget.dart';
import 'package:dvld/features/licenses/international_license/domain/entities/read_entity/new_international_license_read_entity.dart';
import 'package:dvld/features/licenses/international_license/ui/screens/new_international_license_screen/logic/new_international_license_cubit/new_international_license_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NewInternationalLicenseInfo extends StatelessWidget {
  const NewInternationalLicenseInfo({super.key});

  static const String _missingValue = 'N/A';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return BlocBuilder<
      NewInternationalLicenseCubit,
      NewInternationalLicenseCubitState
    >(
      builder: (context, state) {
        final isSuccess = state is NewInternationalLicenseCubitSuccess;
        final isProcessing = state is NewInternationalLicenseCubitProcessing;

        final NewInternationalLicenseReadEntity? entity = switch (state) {
          NewInternationalLicenseCubitEmpty(
            :final newInternationalLicenseReadEntity,
          ) =>
            newInternationalLicenseReadEntity,
          NewInternationalLicenseCubitLoaded(:final newInterLicePrevState) =>
            newInterLicePrevState?.newInternationalLicenseReadEntity,
          NewInternationalLicenseCubitSuccess(:final newInterLicePrevState) =>
            newInterLicePrevState
                ?.newInterLicePrevState
                ?.newInternationalLicenseReadEntity,
          _ => null,
        };

        final bool canIssue = switch (state) {
          NewInternationalLicenseCubitLoaded(:final canIssue) => canIssue,
          _ => false,
        };

        final int? internationalLicenseID = switch (state) {
          NewInternationalLicenseCubitLoaded(:final internationalLicenseID) =>
            internationalLicenseID,
          NewInternationalLicenseCubitSuccess(:final issueILResult) =>
            issueILResult?.interLocalLicenseID,
          _ => null,
        };

        final String ilApplicationIdText = switch (state) {
          NewInternationalLicenseCubitSuccess(:final issueILResult) =>
            issueILResult?.iLApplicationID.toString() ?? _missingValue,
          _ => _missingValue,
        };

        final String localLicenseIdText = switch (state) {
          NewInternationalLicenseCubitLoaded(:final licenseId) =>
            licenseId?.toString() ?? _missingValue,
          NewInternationalLicenseCubitSuccess(:final newInterLicePrevState) =>
            newInterLicePrevState?.licenseId?.toString() ?? _missingValue,
          _ => _missingValue,
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Card(
              elevation: 2,
              color: colorScheme.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: colorScheme.outlineVariant, width: 0.8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Application Info',
                      style: AppTextStyles.titleMedium(
                        context,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const double spacing = 15;
                        final double itemWidth = constraints.maxWidth < 520
                            ? constraints.maxWidth
                            : (constraints.maxWidth - spacing) / 2;

                        return Wrap(
                          spacing: spacing,
                          runSpacing: 14,
                          children: [
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'I.L Application ID',
                                value: ilApplicationIdText,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'I.L License ID',
                                value:
                                    internationalLicenseID?.toString() ??
                                    _missingValue,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Local License ID',
                                value: localLicenseIdText,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Application Date',
                                value:
                                    entity?.applicationDate.toFormattedDate ??
                                    _missingValue,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Issue Date',
                                value:
                                    entity?.issueDate.toFormattedDate ??
                                    _missingValue,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Expiration Date',
                                value:
                                    entity?.expirationDate.toFormattedDate ??
                                    _missingValue,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Created By User',
                                value: entity?.currentUserName ?? _missingValue,
                              ),
                            ),
                            SizedBox(
                              width: itemWidth,
                              child: InfoTileWidget(
                                label: 'Fees',
                                value:
                                    entity?.currentFees.toString() ??
                                    _missingValue,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: internationalLicenseID != null
                      ? () async {
                          await context.pushNamed<bool>(
                            DRoutes.showInternationalLicenseInfoScreen,
                            queryParameters: {
                              'internationalId': internationalLicenseID
                                  .toString(),
                            },
                          );
                        }
                      : null,
                  child: const Text('Show License Info'),
                ),
                TextButton(
                  onPressed: null,
                  child: const Text('Show License History'),
                ),
                horizontalSpace(8),
                AppButton.icon(
                  label: 'Close',
                  icon: Icon(Icons.close, color: semantic.error, size: 20),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    }
                  },
                ),
                AppButton.custom(
                  label: 'Issue License',
                  loading: isProcessing,
                  icon: isProcessing
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.onPrimary,
                          ),
                        )
                      : Icon(
                          Icons.save,
                          size: 20,
                          color: colorScheme.onPrimary,
                        ),
                  onPressed: (canIssue && !isProcessing && !isSuccess)
                      ? () async {
                          final confirm = await AppDialogs.showConfirmation(
                            context: context,
                            title: 'Confirm',
                            cancelText: 'Cancel',
                            confirmText: 'Confirm Issue International License',
                            message:
                                'Are you sure you want to issue this international license?',
                          );
                          if (confirm != true || !context.mounted) return;

                          context
                              .read<NewInternationalLicenseCubit>()
                              .issueLicense();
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
