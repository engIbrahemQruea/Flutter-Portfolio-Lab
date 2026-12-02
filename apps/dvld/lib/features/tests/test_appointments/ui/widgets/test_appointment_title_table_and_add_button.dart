// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dvld/core/helpers/app_dialogs.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/driving_license_application_info/logic/driving_license_application_info_cubit/driving_license_application_info_cubit.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_type.dart';
import 'package:dvld/features/tests/test_appointments/ui/logic/test_appointments_list/test_appointments_list_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TestAppointmentTitleTableAndAddButton extends StatelessWidget {
  const TestAppointmentTitleTableAndAddButton({
    super.key,
    required this.testType,
  });

  final ScheduleTestType testType;

  Future<void> _onPrescheduleSuccess(
    BuildContext context,
    int? localDrLiApplicationId,
    int? personID,
  ) async {
    if (localDrLiApplicationId == null) return;

    final queryParams = <String, String>{
      'localDrLiApplicationId': localDrLiApplicationId.toString(),
      if (personID != null) 'personID': personID.toString(),
    };

    final result = await context.pushNamed<bool>(
      DRoutes.scheduleTestWidgetScreen,
      extra: testType,
      queryParameters: queryParams,
    );

    if (result == true && context.mounted) {
      await context.read<TestAppointmentsListCubit>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final localDrLiApplicationId = context
        .select<DrivingLicenseApplicationInfoCubit, int?>(
          (cubit) => cubit
              .state
              .localDrLiApplicationDetailsReadEntity
              ?.localApplicationEntity
              .localDrLiAppId,
        );

    final personID = context.select<DrivingLicenseApplicationInfoCubit, int?>(
      (cubit) => cubit
          .state
          .localDrLiApplicationDetailsReadEntity
          ?.personEntity
          .personId,
    );

    final canAddAppointment =
        localDrLiApplicationId != null && personID != null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Appointments',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleLarge(
              context,
            ).copyWith(color: colorScheme.onSurface),
          ),
        ),
        const SizedBox(width: 12),
        BlocListener<TestAppointmentsListCubit, TestAppointmentsListCubitState>(
          listenWhen: (previous, current) =>
              previous.canPrescheduleTestStatus !=
              current.canPrescheduleTestStatus,
          listener: (context, state) async {
            if (state.canPrescheduleTestStatus.isFailure) {
              AppDialogs.showFailure(
                context: context,
                title: 'Error',
                buttonText: 'OK',
                message:
                    state.errorMessageCanPrescheduleTest ??
                    'An unexpected error occurred',
              );
            } else if (state.canPrescheduleTestStatus.isSuccess) {
              await _onPrescheduleSuccess(
                context,
                localDrLiApplicationId,
                personID,
              );
            }
          },
          child: AppButton.custom(
            label: 'Add',
            icon: Icon(Icons.add, size: 20, color: colorScheme.onPrimary),
            onPressed: !canAddAppointment
                ? null
                : () {
                    context
                        .read<TestAppointmentsListCubit>()
                        .canPrescheduleTest(
                          testTypeId: testType.value,
                          localDlApplicationId: localDrLiApplicationId,
                          personID: personID,
                        );
                  },
          ),
        ),
      ],
    );
  }
}
