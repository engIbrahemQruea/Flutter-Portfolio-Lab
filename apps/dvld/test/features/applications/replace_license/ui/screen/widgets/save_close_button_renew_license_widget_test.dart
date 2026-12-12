import 'package:bloc_test/bloc_test.dart';
import 'package:dvld/core/routing/routing.dart';
import 'package:dvld/features/applications/replace_license/domain/entities/replace_license_entity.dart';
import 'package:dvld/features/applications/replace_license/ui/logic/replace_license_screen_cubit/replace_license_cubit.dart';
import 'package:dvld/features/applications/replace_license/ui/screen/widgets/save_close_button_renew_license_widget.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/license_entity.dart';
import 'package:dvld/features/login/domain/entities/login_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockReplaceLicenseCubit extends MockCubit<ReplaceLicenseCubitState>
    implements ReplaceLicenseCubit {}

void main() {
  late MockReplaceLicenseCubit mockCubit;
  late ReplaceLicenseCubitLoaded tLoadedState;

  setUp(() {
    mockCubit = MockReplaceLicenseCubit();
    tLoadedState = ReplaceLicenseCubitLoaded(
      replaceLicenseEntity: ReplaceLicenseEntity(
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
      ),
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
        body: BlocProvider<ReplaceLicenseCubit>.value(
          value: mockCubit,
          child: const SaveCloseButtonReplaceLicenseWidget(),
        ),
      ),
    );
  }

  Widget buildRouterSubject({
    required ValueChanged<Map<String, String>> onPushLicenseInfo,
    required ValueChanged<Object?> onPopped,
  }) {
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                final res = await context.push('/replace');
                onPopped(res);
              },
              child: const Text('Open Replace'),
            ),
          ),
        ),
        GoRoute(
          path: '/replace',
          builder: (context, state) => Scaffold(
            body: BlocProvider<ReplaceLicenseCubit>.value(
              value: mockCubit,
              child: const SaveCloseButtonReplaceLicenseWidget(),
            ),
          ),
        ),
        GoRoute(
          path: DRoutes.showLicenseInfoScreen,
          name: DRoutes.showLicenseInfoScreen,
          builder: (context, state) {
            onPushLicenseInfo(state.uri.queryParameters);
            return const Scaffold(body: Text('License Info Screen'));
          },
        ),
      ],
    );

    return MaterialApp.router(routerConfig: router);
  }

  group('SaveCloseButtonReplaceLicenseWidget', () {
    testWidgets(
      'renders all action buttons with Show New License Info, Show License History, and Issue Replacement disabled in Initial state',
      (tester) async {
        when(() => mockCubit.state).thenReturn(ReplaceLicenseCubitInitial());

        await tester.pumpWidget(buildSubject());

        final showNewInfoButton = tester.widget<TextButton>(
          find.widgetWithText(TextButton, 'Show New License Info'),
        );
        final showHistoryButton = tester.widget<TextButton>(
          find.widgetWithText(TextButton, 'Show License History'),
        );

        expect(showNewInfoButton.onPressed, isNull);
        expect(showHistoryButton.onPressed, isNull);
        expect(find.text('Close'), findsOneWidget);
        expect(find.text('Issue Replacement'), findsOneWidget);

        await tester.tap(find.text('Issue Replacement'));
        await tester.pump();
        verifyNever(() => mockCubit.issueReplacement());
      },
    );

    testWidgets(
      'renders loading indicator on Issue Replacement button when state is Loading',
      (tester) async {
        when(() => mockCubit.state).thenReturn(ReplaceLicenseCubitLoading());

        await tester.pumpWidget(buildSubject());
        await tester.pump();

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets(
      'enables Show License History and shows Under Development dialog when tapped in Loaded state',
      (tester) async {
        when(() => mockCubit.state).thenReturn(
          tLoadedState.copyWith(canReplace: false, showLicenseInfoHistory: true),
        );

        await tester.pumpWidget(buildSubject());

        await tester.tap(find.text('Show License History'));
        await tester.pumpAndSettle();

        expect(find.text('Note'), findsOneWidget);
        expect(find.text('Under Development'), findsOneWidget);
        expect(find.text('OK'), findsOneWidget);
      },
    );

    testWidgets(
      'shows confirmation dialog and calls issueReplacement when Yes is tapped',
      (tester) async {
        when(() => mockCubit.state).thenReturn(tLoadedState);
        when(() => mockCubit.issueReplacement()).thenAnswer((_) async {});

        await tester.pumpWidget(buildSubject());

        await tester.tap(find.text('Issue Replacement'));
        await tester.pumpAndSettle();

        expect(find.text('Confirmation'), findsOneWidget);
        expect(
          find.text('Are you sure you want to replace this license?'),
          findsOneWidget,
        );

        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();

        verify(() => mockCubit.issueReplacement()).called(1);
      },
    );

    testWidgets(
      'does not call issueReplacement when No is tapped in confirmation dialog',
      (tester) async {
        when(() => mockCubit.state).thenReturn(tLoadedState);

        await tester.pumpWidget(buildSubject());

        await tester.tap(find.text('Issue Replacement'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('No'));
        await tester.pumpAndSettle();

        verifyNever(() => mockCubit.issueReplacement());
      },
    );

    testWidgets(
      'navigates to ShowLicenseInfoScreen with newLicenseId when Show New License Info is tapped in Success state',
      (tester) async {
        Map<String, String>? capturedParams;
        when(() => mockCubit.state).thenReturn(
          ReplaceLicenseCubitSuccess(
            replaceLicenseResult: (applicationId: 200, newLicenseId: 55),
            replaceLicensePrevious: tLoadedState,
          ),
        );

        await tester.pumpWidget(
          buildRouterSubject(
            onPushLicenseInfo: (params) => capturedParams = params,
            onPopped: (_) {},
          ),
        );
        await tester.tap(find.text('Open Replace'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Show New License Info'));
        await tester.pumpAndSettle();

        expect(find.text('License Info Screen'), findsOneWidget);
        expect(
          capturedParams,
          equals({'localDrLiApplicationId': '0', 'licenseId': '55'}),
        );
      },
    );

    testWidgets(
      'pops with true when Close is tapped in Success state',
      (tester) async {
        Object? poppedResult;
        when(() => mockCubit.state).thenReturn(
          ReplaceLicenseCubitSuccess(
            replaceLicenseResult: (applicationId: 200, newLicenseId: 55),
            replaceLicensePrevious: tLoadedState,
          ),
        );

        await tester.pumpWidget(
          buildRouterSubject(
            onPushLicenseInfo: (_) {},
            onPopped: (res) => poppedResult = res,
          ),
        );
        await tester.tap(find.text('Open Replace'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        expect(find.text('Open Replace'), findsOneWidget);
        expect(poppedResult, isTrue);
      },
    );
  });
}
