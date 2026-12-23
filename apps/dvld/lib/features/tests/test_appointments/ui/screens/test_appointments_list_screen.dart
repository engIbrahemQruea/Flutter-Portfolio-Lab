// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/core/theming/app_semantic_colors.dart';
import 'package:dvld/core/theming/app_text_styles.dart';
import 'package:dvld/core/widgets/app_button.dart';
import 'package:dvld/features/applications/driving_license_services/new_driving_license/local_license/ui/widgets/driving_license_application_info/driving_license_application_info.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_type.dart';
import 'package:dvld/features/tests/schedule_test/ui/screens/widgets/schedule_test_type_presentation_x.dart';
import 'package:dvld/features/tests/test_appointments/ui/logic/test_appointments_list/test_appointments_list_cubit.dart';
import 'package:dvld/features/tests/test_appointments/ui/widgets/list_test_appointment_data_source.dart';
import 'package:dvld/features/tests/test_appointments/ui/widgets/menu_test_appointment/test_appointment_show_context_menu.dart';
import 'package:dvld/features/tests/test_appointments/ui/widgets/test_appointment_title_table_and_add_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class TestAppointmentsListScreen extends StatelessWidget {
  const TestAppointmentsListScreen({super.key, required this.testType});

  final ScheduleTestType testType;

  static const double _minGridHeight = 260;
  static const double _maxGridHeight = 420;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic =
        Theme.of(context).extension<AppSemanticColors>() ??
        AppSemanticColors.light;
    final listCubit = context.read<TestAppointmentsListCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          testType.title,
          style: AppTextStyles.titleLarge(
            context,
          ).copyWith(color: colorScheme.onSurface),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isShortHeight = constraints.maxHeight < 600;
            final dynamicMaxHeight = isShortHeight
                ? (constraints.maxHeight * 0.45).clamp(180.0, 300.0)
                : _maxGridHeight;
            final dynamicMinHeight = isShortHeight
                ? (constraints.maxHeight * 0.3).clamp(140.0, 220.0)
                : _minGridHeight;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: isShortHeight ? 6 : 10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const DrivingLicenseApplicationInfo(),
                  SizedBox(height: isShortHeight ? 6 : 10),
                  TestAppointmentTitleTableAndAddButton(testType: testType),
                  SizedBox(height: isShortHeight ? 6 : 10),
                  BlocBuilder<
                    TestAppointmentsListCubit,
                    TestAppointmentsListCubitState
                  >(
                    buildWhen: (previous, current) =>
                        previous.testAppointments != current.testAppointments ||
                        previous.testAppointmentState !=
                            current.testAppointmentState ||
                        previous.errorMessage != current.errorMessage,
                    builder: (context, state) {
                      if (state.testAppointmentState.isLoading) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }

                      if (state.testAppointmentState.isFailure) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text(
                              state.errorMessage ?? 'Something went wrong',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyLarge(
                                context,
                              ).copyWith(color: semantic.error),
                            ),
                          ),
                        );
                      }

                      final testAppointments = state.testAppointments;
                      if (testAppointments == null || testAppointments.isEmpty) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text(
                              'No test appointments for this application',
                              style: AppTextStyles.titleMedium(
                                context,
                              ).copyWith(color: colorScheme.onSurfaceVariant),
                            ),
                          ),
                        );
                      }

                      return ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: dynamicMinHeight,
                          maxHeight: dynamicMaxHeight,
                        ),
                        child: SfDataGrid(
                      source: ListTestAppointmentsDataSource(
                        listTestAppointments: testAppointments,
                      ),
                      selectionMode: SelectionMode.single,
                      allowSorting: true,
                      allowFiltering: true,
                      showColumnHeaderIconOnHover: true,
                      columnWidthMode: ColumnWidthMode.auto,
                      columnWidthCalculationRange:
                          ColumnWidthCalculationRange.allRows,
                      gridLinesVisibility: GridLinesVisibility.both,
                      headerGridLinesVisibility: GridLinesVisibility.both,
                      footer: Container(
                        alignment: Alignment.center,
                        color: colorScheme.surfaceContainerLow,
                        child: Text(
                          'Total Records: ${testAppointments.length}',
                          style: AppTextStyles.labelLarge(context).copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                      onCellSecondaryTap: (details) async {
                        final rowIndex = details.rowColumnIndex.rowIndex;
                        if (rowIndex <= 0 ||
                            rowIndex > testAppointments.length) {
                          return;
                        }

                        final selectedApp = testAppointments[rowIndex - 1];
                        final selectedTestId = selectedApp.testAppointmentID;
                        if (selectedTestId == null) return;

                        final selectedAction = await context
                            .showTestAppointmentContextMenu(
                              details.globalPosition,
                            );

                        if (selectedAction == null || !context.mounted) return;

                        final isSuccess = await handleTestAppointmentMenuAction(
                          context,
                          selectedAction,
                          selectedTestId,
                          selectedApp.localDrLiApplicationID,
                          testType,
                        );

                        if (isSuccess && context.mounted) {
                          await listCubit.refresh();
                        }
                      },
                      columns: _buildGridColumns(context),
                    ),
                  );
                },
              ),
              Align(
                alignment: Alignment.center,
                child: AppButton.icon(
                  label: 'Close',
                  icon: Icon(Icons.close, size: 20, color: semantic.error),
                  onPressed: () => context.pop(true),
                ),
              ),
            ],
          ),
        );
          },
        ),
      ),
    );
  }

  List<GridColumn> _buildGridColumns(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    const columnMap = {
      'testAppointmentID': 'Appointment ID',
      'appointmentDate': 'Appointment Date',
      'paidFees': 'Paid Fees',
      'isLocked': 'Is Locked',
    };

    return [
      for (final MapEntry(:key, :value) in columnMap.entries)
        GridColumn(
          columnName: key,
          label: Container(
            color: colorScheme.surfaceContainerLow,
            padding: const EdgeInsets.all(8.0),
            alignment: Alignment.center,
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelLarge(context).copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ),
    ];
  }
}
