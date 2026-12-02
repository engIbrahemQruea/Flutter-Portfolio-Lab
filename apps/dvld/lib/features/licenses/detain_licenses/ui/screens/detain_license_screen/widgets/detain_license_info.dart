import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/helpers/extensions_x/date_time_extensions_x.dart';
import 'package:dvld/core/helpers/spacing.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/core/widgets/info_tile_widget.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_screen/logic/detain_license_cubit/detain_license_cubit.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_screen/widgets/fine_fees_field.dart';
import 'package:dvld/features/licenses/detain_licenses/ui/screens/detain_license_screen/widgets/validatoin_fine_fees_field.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DetainLicenseInfo extends StatefulWidget {
  const DetainLicenseInfo({super.key});

  @override
  State<DetainLicenseInfo> createState() => _DetainInfoState();
}

class _DetainInfoState extends State<DetainLicenseInfo> {
  final _formKey = GlobalKey<FormState>();
  final _feesController = TextEditingController();
  final _feesFocus = FocusNode();

  static const String _missingValue = 'N/A';

  @override
  void dispose() {
    _feesController.dispose();
    _feesFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;

    return BlocBuilder<DetainLicenseCubit, DetainLicenseCubitState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final isSuccess = state is DetainLicenseCubitSuccess;
        final isProcessing = state is DetainLicenseCubitProcessing;

        final DetainLicenseCubitLoaded? loadedState = switch (state) {
          DetainLicenseCubitLoaded() => state,
          DetainLicenseCubitProcessing(:final detainLicensePrevious) =>
            detainLicensePrevious,
          DetainLicenseCubitSuccess(:final detainLicensePrevious) =>
            detainLicensePrevious,
          _ => null,
        };

        final bool canDetain = switch (state) {
          DetainLicenseCubitLoaded(:final canDetain) => canDetain,
          _ => false,
        };

        final int? detainId = switch (state) {
          DetainLicenseCubitSuccess(:final newDetainLicenseID) =>
            newDetainLicenseID,
          _ => null,
        };

        final int? licenseId = loadedState?.licenseID;
        final DateTime? detainDate =
            loadedState?.detainNoLicenseCubit?.detainDate;
        final String? createdByUser =
            loadedState?.detainNoLicenseCubit?.loginEntity.userName;

        final bool isFormEnabled = canDetain && !isProcessing && !isSuccess;

        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Card(
                elevation: 2,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: colorScheme.outlineVariant,
                    width: 0.8,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Detain License Info',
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
                            runSpacing: 16,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SizedBox(
                                width: itemWidth,
                                child: InfoTileWidget(
                                  label: 'Detain ID',
                                  valueColor: detainId != null
                                      ? semantic.success
                                      : null,
                                  value: detainId?.toString() ?? _missingValue,
                                ),
                              ),
                              SizedBox(
                                width: itemWidth,
                                child: InfoTileWidget(
                                  label: 'License ID',
                                  value: licenseId?.toString() ?? _missingValue,
                                ),
                              ),
                              SizedBox(
                                width: itemWidth,
                                child: InfoTileWidget(
                                  label: 'Detain Date',
                                  value:
                                      detainDate?.toFormattedDate ??
                                      _missingValue,
                                ),
                              ),
                              SizedBox(
                                width: itemWidth,
                                child: InfoTileWidget(
                                  label: 'Created By User',
                                  value: createdByUser ?? _missingValue,
                                ),
                              ),
                              SizedBox(
                                width: itemWidth,
                                child: FineFeesField(
                                  width: null,
                                  controller: _feesController,
                                  focusNode: _feesFocus,
                                  isEnabled: isFormEnabled,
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
                alignment: WrapAlignment.spaceBetween,
                runSpacing: 12,
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      TextButton(
                        onPressed: isSuccess && licenseId != null
                            ? () {
                                context.pushNamed<bool>(
                                  DRoutes.showLicenseInfoScreen,
                                  queryParameters: {
                                    'localDrLiApplicationId': '0',
                                    'licenseId': licenseId.toString(),
                                  },
                                );
                              }
                            : null,
                        child: const Text('Show New License Info'),
                      ),
                      TextButton(
                        onPressed: () {
                          AppDialogs.showWarning(
                            context: context,
                            title: 'Note',
                            message: 'Under Development',
                            buttonText: 'OK',
                          );
                        },
                        child: const Text('Show License History'),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 12,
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
                          if (context.canPop()) {
                            context.pop();
                          }
                        },
                      ),
                      horizontalSpace(4),
                      AppButton.custom(
                        label: 'Detain',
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
                        onPressed: isFormEnabled
                            ? () async {
                                if (!(_formKey.currentState?.validate() ??
                                    false)) {
                                  return;
                                }
                                final confirm = await AppDialogs.showConfirmation(
                                  context: context,
                                  title: 'Confirm',
                                  cancelText: 'Cancel',
                                  confirmText: 'Confirm Detain License',
                                  message:
                                      'Are you sure you want to detain this license?',
                                );
                                if (confirm != true || !context.mounted) return;

                                final fees = ValidationFineFeesField.parse(
                                  _feesController.text.trim(),
                                );
                                if (fees == null) return;

                                context
                                    .read<DetainLicenseCubit>()
                                    .detainLicense(fees.value);
                              }
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
