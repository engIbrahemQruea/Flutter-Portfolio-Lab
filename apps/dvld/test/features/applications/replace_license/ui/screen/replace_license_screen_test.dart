import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dvld/features/applications/replace_license/domain/entities/replace_license_entity.dart';
import 'package:dvld/features/applications/replace_license/ui/logic/replace_license_screen_cubit/replace_license_cubit.dart';
import 'package:dvld/features/applications/replace_license/ui/screen/replace_license_screen.dart';
import 'package:dvld/features/applications/replace_license/ui/screen/widgets/replace_license_info.dart';
import 'package:dvld/features/applications/replace_license/ui/screen/widgets/replacement_type_selector.dart';
import 'package:dvld/features/applications/replace_license/ui/screen/widgets/save_close_button_renew_license_widget.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_details_entity.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/driver_license_info_with_filter_selector.dart';
import 'package:dvld/features/licenses/licenses_core/ui/control_widgets/driver_license_info_with_filter/logic/driver_license_info_with_filter_cubit/driver_license_info_with_filter_cubit.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockReplaceLicenseCubit extends MockCubit<ReplaceLicenseCubitState>
    implements ReplaceLicenseCubit {}

class MockDriverLicenseInfoWithFilterCubit
    extends MockCubit<DriverLicenseInfoWithFilterCubitState>
    implements DriverLicenseInfoWithFilterCubit {}

void main() {
  late MockReplaceLicenseCubit mockReplaceCubit;
  late MockDriverLicenseInfoWithFilterCubit mockFilterCubit;
  late ReplaceLicenseEntity tReplaceLicenseEntity;
  late LicenseDetailsEntity tLicenseDetailsEntity;

  setUp(() {
    mockReplaceCubit = MockReplaceLicenseCubit();
    mockFilterCubit = MockDriverLicenseInfoWithFilterCubit();

    when(
      () => mockFilterCubit.state,
    ).thenReturn(DriverLicenseInfoWithFilterCubitInitial());

    tReplaceLicenseEntity = ReplaceLicenseEntity(
      licenseEntity: LicenseEntity(
        licenseID: 42,
        applicationId: 100,
        driverId: 10,
        licenseClass: 3,
        issueDate: DateTime(2024, 1, 1),
        expirationDate: DateTime(2034, 1, 1),
        paidFees: 20.0,
        isActive: true,
        issueReason: IssueReason.firstTime,
        createdByUserId: 1,
      ),
      loginEntity: const LoginEntity(
        userId: 1,
        personId: 1,
        userName: 'admin_user',
        isActive: true,
        password: 'secret',
      ),
    );

    tLicenseDetailsEntity = LicenseDetailsEntity(
      licenseID: 42,
      className: 'Class 3 - Ordinary driving license',
      nationalNo: 'N1234',
      issueDate: DateTime(2024, 1, 1),
      expirationDate: DateTime(2034, 1, 1),
      isActive: true,
      notes: null,
      issueReason: 1,
      driverID: 10,
      fullName: 'Omar Hassan',
      gender: 0,
      dateOfBirth: DateTime(1995, 5, 10),
      imagePath: '',
      isDetained: false,
    );
  });

  Widget buildSubject() {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<ReplaceLicenseCubit>.value(value: mockReplaceCubit),
          BlocProvider<DriverLicenseInfoWithFilterCubit>.value(
            value: mockFilterCubit,
          ),
        ],
        child: const ReplaceLicenseScreen(),
      ),
    );
  }

  group('ReplaceLicenseScreen', () {
    testWidgets(
      'renders AppBar and core sections while hiding ReplacementTypeSelector in Initial state',
      (tester) async {
        when(
          () => mockReplaceCubit.state,
        ).thenReturn(ReplaceLicenseCubitInitial());

        await tester.pumpWidget(buildSubject());

        expect(find.text('Replace Lost or Damaged License'), findsOneWidget);
        expect(
          find.byType(DriverLicenseInfoWithFilterSelector),
          findsOneWidget,
        );
        expect(find.byType(ReplacementTypeSelector), findsNothing);
        expect(find.byType(ReplaceLicenseInfo), findsOneWidget);
        expect(
          find.byType(SaveCloseButtonReplaceLicenseWidget),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'renders ReplacementTypeSelector in NotLoaded state and calls changeReason when reason is tapped',
      (tester) async {
        when(() => mockReplaceCubit.state).thenReturn(
          const ReplaceLicenseCubitNotLoaded(
            selectedReason: IssueReason.replacementForDamaged,
            applicationFees: 5.0,
          ),
        );
        when(
          () => mockReplaceCubit.changeReason(IssueReason.replacementForLost),
        ).thenAnswer((_) async {});

        await tester.pumpWidget(buildSubject());

        expect(find.byType(ReplacementTypeSelector), findsOneWidget);

        await tester.tap(find.text('Replacement For Lost'));
        await tester.pump();

        verify(
          () => mockReplaceCubit.changeReason(IssueReason.replacementForLost),
        ).called(1);
      },
    );

    testWidgets(
      'calls initReplaceLicense when DriverLicenseInfoWithFilterCubit emits Loaded',
      (tester) async {
        final filterController =
            StreamController<DriverLicenseInfoWithFilterCubitState>();
        addTearDown(filterController.close);

        when(() => mockReplaceCubit.state).thenReturn(
          const ReplaceLicenseCubitNotLoaded(
            selectedReason: IssueReason.replacementForDamaged,
            applicationFees: 5.0,
          ),
        );
        when(
          () => mockReplaceCubit.initReplaceLicense(oldLicenseId: 42),
        ).thenAnswer((_) async {});
        whenListen(mockFilterCubit, filterController.stream);

        await tester.pumpWidget(buildSubject());

        filterController.add(
          DriverLicenseInfoWithFilterCubitLoaded(
            42,
            licenseInfoDetails: tLicenseDetailsEntity,
          ),
        );
        await tester.pump();

        verify(
          () => mockReplaceCubit.initReplaceLicense(oldLicenseId: 42),
        ).called(1);
      },
    );

    testWidgets(
      'disables DriverLicenseInfoWithFilterSelector when Success state has filterWidgetEnable=false',
      (tester) async {
        final loadedPrev = ReplaceLicenseCubitLoaded(
          replaceLicenseEntity: tReplaceLicenseEntity,
          applicationFees: 15.0,
          canReplace: true,
          showLicenseInfo: true,
          showLicenseInfoHistory: true,
        );
        when(() => mockReplaceCubit.state).thenReturn(
          ReplaceLicenseCubitSuccess(
            replaceLicenseResult: (applicationId: 200, newLicenseId: 55),
            replaceLicensePrevious: loadedPrev,
            filterWidgetEnable: false,
          ),
        );

        await tester.pumpWidget(buildSubject());

        final selector = tester.widget<DriverLicenseInfoWithFilterSelector>(
          find.byType(DriverLicenseInfoWithFilterSelector),
        );
        expect(selector.filterEnabled, isFalse);
        expect(find.byType(ReplacementTypeSelector), findsNothing);
      },
    );
  });
}
