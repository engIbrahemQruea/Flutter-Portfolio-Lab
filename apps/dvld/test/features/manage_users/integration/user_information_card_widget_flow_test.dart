import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/routing/routes.dart';
import 'package:dvld/features/manage_users/data/datasources/user_local_data_source.dart';
import 'package:dvld/features/manage_users/data/models/user_model.dart';
import 'package:dvld/features/manage_users/data/repositoriesImp/user_repository_impl.dart';
import 'package:dvld/features/manage_users/domain/entities/user_entity.dart';
import 'package:dvld/features/manage_users/domain/repositories/user_repository.dart';
import 'package:dvld/features/manage_users/domain/usecases/get_user_info_by_user_id_use_case.dart';
import 'package:dvld/features/manage_users/presentation/logic/user_information_card_cubit/user_information_card_cubit.dart';
import 'package:dvld/features/manage_users/presentation/screens/shared_user_widgets/user_information_card_widget/user_information_card_widget.dart';
import 'package:dvld/features/people/data/data_sources/local_data_sources/local_data_source.dart';
import 'package:dvld/features/people/data/models/people_models.dart';
import 'package:dvld/features/people/data/repos_imp/people_repos_imp.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/get_country_name_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_id_use_case.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockUserLocalDataSource extends Mock implements UserLocalDataSource {}

class MockPeopleLocalDataSource extends Mock implements PeopleLocalDataSource {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final binding = AutomatedTestWidgetsFlutterBinding.instance;
  binding.window.physicalSizeTestValue = const Size(1200, 1000);
  binding.window.devicePixelRatioTestValue = 1.0;

  WidgetController.hitTestWarningShouldBeFatal = false;

  late MockUserLocalDataSource mockUserDataSource;
  late MockPeopleLocalDataSource mockPeopleDataSource;

  const tUserId = 1;
  const tPersonId = 10;
  const tCountryId = 1;

  final tUserModel = UserModel(
    userID: tUserId,
    personID: tPersonId,
    userName: 'admin',
    password: 'password123',
    isActive: true,
  );

  final tPersonModel = PeopleModels(
    personId: tPersonId,
    nationalNo: '123456789',
    firstName: 'John',
    secondName: 'M',
    thirdName: 'D',
    lastName: 'Doe',
    dateOfBirth: '1990-01-01',
    gender: 0,
    address: '123 Main St',
    phone: '555-1234',
    email: 'john@example.com',
    nationalityCountryId: tCountryId,
    imagePath: null,
  );

  final tUpdatedPersonModel = PeopleModels(
    personId: tPersonId,
    nationalNo: '123456789',
    firstName: 'Jane',
    secondName: 'A',
    thirdName: 'B',
    lastName: 'Smith',
    dateOfBirth: '1992-05-10',
    gender: 1,
    address: '456 Oak Ave',
    phone: '555-9999',
    email: 'jane@example.com',
    nationalityCountryId: tCountryId,
    imagePath: null,
  );

  setUp(() async {
    mockUserDataSource = MockUserLocalDataSource();
    mockPeopleDataSource = MockPeopleLocalDataSource();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());
    di.getIt.registerSingleton<UserLocalDataSource>(mockUserDataSource);
    di.getIt.registerSingleton<PeopleLocalDataSource>(mockPeopleDataSource);

    di.getIt.registerLazySingleton<UserRepository>(
      () => UserRepositoryImpl(di.getIt<UserLocalDataSource>()),
    );
    di.getIt.registerLazySingleton<PeopleRepos>(
      () => PeopleReposImp(di.getIt<PeopleLocalDataSource>()),
    );

    di.getIt.registerLazySingleton<GetUserInfoByUserIdUseCase>(
      () => GetUserInfoByUserIdUseCase(di.getIt<UserRepository>()),
    );
    di.getIt.registerLazySingleton<GetInfoByIdUseCase>(
      () => GetInfoByIdUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton<GetCountryNameByIdUseCase>(
      () => GetCountryNameByIdUseCase(di.getIt<PeopleRepos>()),
    );

    di.getIt.registerFactory<UserInformationCardCubit>(
      () => UserInformationCardCubit(
        di.getIt<GetUserInfoByUserIdUseCase>(),
        di.getIt<GetInfoByIdUseCase>(),
        di.getIt<GetCountryNameByIdUseCase>(),
      ),
    );
  });

  tearDown(() async {
    await di.getIt.reset();
  });

  Future<void> pumpCard(
    WidgetTester tester, {
    int? userId = tUserId,
    void Function(UserEntity?)? onUserSelected,
  }) async {
    final router = GoRouter(
      initialLocation: '/card',
      routes: [
        GoRoute(
          path: '/card',
          builder: (context, state) => BlocProvider(
            create: (context) =>
                di.getIt<UserInformationCardCubit>()
                  ..getUserDetails(userId: userId),
            child: Scaffold(
              body: SingleChildScrollView(
                child: UserInformationCardWidget(
                  onUserSelected: onUserSelected,
                ),
              ),
            ),
          ),
        ),
        GoRoute(
          path: DRoutes.addUpdatePeopleScreen,
          name: DRoutes.addUpdatePeopleScreen,
          builder: (context, state) {
            final personId = state.uri.queryParameters['personId'];
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('EditPerson:$personId'),
                    ElevatedButton(
                      onPressed: () => context.pop(true),
                      child: const Text('Done Editing'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router, theme: ThemeData.light()),
    );
    await tester.pumpAndSettle();
  }

  group('UserInformationCardWidget - Feature Integration Tests', () {
    testWidgets(
      'Happy Path - Emits onUserSelected, renders PersonInformationCard and LoginInformationUserWidget',
      (WidgetTester tester) async {
        UserEntity? selectedUser;
        when(
          () => mockUserDataSource.getUserInfoById(userID: tUserId),
        ).thenAnswer((_) async => tUserModel);
        when(
          () => mockPeopleDataSource.getInfoById(personID: tPersonId),
        ).thenAnswer((_) async => tPersonModel);
        when(
          () => mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
        ).thenAnswer((_) async => 'Jordan');

        await pumpCard(tester, onUserSelected: (u) => selectedUser = u);

        expect(find.byType(UserInformationCardWidget), findsOneWidget);
        expect(find.text('Person Information'), findsOneWidget);
        expect(find.text('Login Information'), findsOneWidget);
        expect(find.text('John M D Doe'), findsOneWidget);
        expect(find.text('User ID : 1'), findsOneWidget);
        expect(find.text('User Name : admin'), findsOneWidget);
        expect(selectedUser?.userID, tUserId);
      },
    );

    testWidgets(
      'Edit Info flow - Navigates to AddUpdatePeopleScreen and refreshes person details on return true',
      (WidgetTester tester) async {
        var personCallCount = 0;
        when(
          () => mockUserDataSource.getUserInfoById(userID: tUserId),
        ).thenAnswer((_) async => tUserModel);
        when(
          () => mockPeopleDataSource.getInfoById(personID: tPersonId),
        ).thenAnswer((_) async {
          personCallCount++;
          return personCallCount == 1 ? tPersonModel : tUpdatedPersonModel;
        });
        when(
          () => mockPeopleDataSource.getCountryNameById(countryId: tCountryId),
        ).thenAnswer((_) async => 'Jordan');

        await pumpCard(tester);

        expect(find.text('John M D Doe'), findsOneWidget);

        await tester.tap(find.text('Edit Info'));
        await tester.pumpAndSettle();

        expect(find.text('EditPerson:$tPersonId'), findsOneWidget);

        await tester.tap(find.text('Done Editing'));
        await tester.pumpAndSettle();

        expect(find.text('Jane A B Smith'), findsOneWidget);
        verify(
          () => mockPeopleDataSource.getInfoById(personID: tPersonId),
        ).called(2);
      },
    );

    testWidgets(
      'Failure Flow - Shows Error Loading User dialog on DataSource DatabaseQueryException',
      (WidgetTester tester) async {
        when(
          () => mockUserDataSource.getUserInfoById(userID: tUserId),
        ).thenThrow(const DatabaseQueryException('DB read failed'));

        await pumpCard(tester);

        expect(find.text('Error Loading User'), findsOneWidget);
        expect(find.text('DB read failed'), findsOneWidget);
      },
    );
  });
}
