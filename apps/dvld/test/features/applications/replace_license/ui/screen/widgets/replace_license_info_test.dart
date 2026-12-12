import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dvld/core/helpers/extensions_x/extensions_x.dart';
import 'package:dvld/features/applications/replace_license/domain/entities/replace_license_entity.dart';
import 'package:dvld/features/applications/replace_license/ui/logic/replace_license_screen_cubit/replace_license_cubit.dart';
import 'package:dvld/features/applications/replace_license/ui/screen/widgets/replace_license_info.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockReplaceLicenseCubit extends MockCubit<ReplaceLicenseCubitState>
    implements ReplaceLicenseCubit {}

void main() {
  late MockReplaceLicenseCubit mockCubit;
  late ReplaceLicenseEntity tReplaceLicenseEntity;
  late ReplaceLicenseCubitLoaded tLoadedState;

  setUp(() {
    mockCubit = MockReplaceLicenseCubit();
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
    tLoadedState = ReplaceLicenseCubitLoaded(
      replaceLicenseEntity: tReplaceLicenseEntity,
      applicationFees: 15.0,
      canReplace: true,
      showLicenseInfo: true,
      showLicenseInfoHistory: true,
      selectedReason: IssueReason.replacementForDamaged,
    );
  });

  Widget buildSubject() {
    return MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: BlocProvider<ReplaceLicenseCubit>.value(
            value: mockCubit,
            child: const ReplaceLicenseInfo(),
          ),
        ),
      ),
    );
  }

  group('ReplaceLicenseInfo', () {
    testWidgets(
      'renders N/A placeholders when state is ReplaceLicenseCubitInitial',
      (tester) async {
        when(() => mockCubit.state).thenReturn(ReplaceLicenseCubitInitial());

        await tester.pumpWidget(buildSubject());

        expect(
          find.text('Application Info For License Replacement'),
          findsOneWidget,
        );
        expect(find.text('Replaced License ID: N/A'), findsOneWidget);
        expect(find.text('R.L Application ID:'), findsOneWidget);
        expect(find.text('Application Date:'), findsOneWidget);
        expect(find.text(DateTime.now().toFormattedDate), findsOneWidget);
        expect(find.text('Application Fees:'), findsOneWidget);
        expect(find.text('Old License ID:'), findsOneWidget);
        expect(find.text('Created By User:'), findsOneWidget);
        expect(find.text('N/A'), findsNWidgets(4));
      },
    );

    testWidgets(
      'renders license and user details when state is ReplaceLicenseCubitLoaded',
      (tester) async {
        when(() => mockCubit.state).thenReturn(tLoadedState);

        await tester.pumpWidget(buildSubject());

        expect(find.text('Replaced License ID: N/A'), findsOneWidget);
        expect(find.text('15.0'), findsOneWidget);
        expect(find.text('42'), findsOneWidget);
        expect(find.text('admin_user'), findsOneWidget);
        expect(find.text('N/A'), findsOneWidget);
      },
    );

    testWidgets(
      'renders replaced license ID and application ID when state is ReplaceLicenseCubitSuccess',
      (tester) async {
        when(() => mockCubit.state).thenReturn(
          ReplaceLicenseCubitSuccess(
            replaceLicenseResult: (applicationId: 200, newLicenseId: 55),
            replaceLicensePrevious: tLoadedState,
            filterWidgetEnable: true,
          ),
        );

        await tester.pumpWidget(buildSubject());

        expect(find.text('Replaced License ID: 55'), findsOneWidget);
        expect(find.text('200'), findsOneWidget);
        expect(find.text('15.0'), findsOneWidget);
        expect(find.text('42'), findsOneWidget);
        expect(find.text('admin_user'), findsOneWidget);
      },
    );

    testWidgets(
      'shows loading dialog when ReplaceLicenseCubitLoading is emitted',
      (tester) async {
        final controller = StreamController<ReplaceLicenseCubitState>();
        addTearDown(controller.close);
        when(() => mockCubit.state).thenReturn(ReplaceLicenseCubitInitial());
        whenListen(mockCubit, controller.stream);

        await tester.pumpWidget(buildSubject());
        controller.add(ReplaceLicenseCubitLoading());
        await tester.pump();

        expect(find.byType(Dialog), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets(
      'shows warning dialog when Loaded state emits a non-empty errorMessage',
      (tester) async {
        final controller = StreamController<ReplaceLicenseCubitState>();
        addTearDown(controller.close);
        when(() => mockCubit.state).thenReturn(ReplaceLicenseCubitInitial());
        whenListen(mockCubit, controller.stream);

        await tester.pumpWidget(buildSubject());
        controller.add(
          tLoadedState.copyWith(
            canReplace: false,
            errorMessage: 'Selected License is not Active',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Warning'), findsOneWidget);
        expect(find.text('Selected License is not Active'), findsOneWidget);
        expect(find.text('Close'), findsOneWidget);
      },
    );

    testWidgets(
      'shows failure dialog when ReplaceLicenseCubitFailure is emitted',
      (tester) async {
        final controller = StreamController<ReplaceLicenseCubitState>();
        addTearDown(controller.close);
        when(() => mockCubit.state).thenReturn(ReplaceLicenseCubitInitial());
        whenListen(mockCubit, controller.stream);

        await tester.pumpWidget(buildSubject());
        controller.add(
          const ReplaceLicenseCubitFailure(errorMessage: 'Database failed'),
        );
        await tester.pumpAndSettle();

        expect(find.text('Failure'), findsOneWidget);
        expect(find.text('Database failed'), findsOneWidget);
        expect(find.text('Close'), findsOneWidget);
      },
    );

    testWidgets(
      'shows success dialog when ReplaceLicenseCubitSuccess is emitted',
      (tester) async {
        final controller = StreamController<ReplaceLicenseCubitState>();
        addTearDown(controller.close);
        when(() => mockCubit.state).thenReturn(ReplaceLicenseCubitInitial());
        whenListen(mockCubit, controller.stream);

        await tester.pumpWidget(buildSubject());
        controller.add(
          ReplaceLicenseCubitSuccess(
            replaceLicenseResult: (applicationId: 200, newLicenseId: 55),
            replaceLicensePrevious: tLoadedState,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Success'), findsOneWidget);
        expect(find.text('License Replacement Successfully'), findsOneWidget);
        expect(find.text('OK'), findsOneWidget);
      },
    );
  });
}
