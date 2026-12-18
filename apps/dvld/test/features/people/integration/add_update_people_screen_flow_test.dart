import 'package:dvld/core/di/dependency_injection.dart' as di;
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/features/people/data/data_sources/local_data_sources/local_data_source.dart';
import 'package:dvld/features/people/data/models/country_model.dart';
import 'package:dvld/features/people/data/models/people_models.dart';
import 'package:dvld/features/people/data/repos_imp/people_repos_imp.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';
import 'package:dvld/features/people/domain/usecases/add_people_use_case.dart';
import 'package:dvld/features/people/domain/usecases/get_info_by_id_use_case.dart';
import 'package:dvld/features/people/domain/usecases/is_national_no_exists_use_case.dart';
import 'package:dvld/features/people/domain/usecases/update_people_use_case.dart';
import 'package:dvld/features/people/presentation/logic/add_pdate_form/add_update_form_cubit.dart';
import 'package:dvld/features/people/presentation/logic/controllers/add_update_people_form_controllers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockPeopleLocalDataSource extends Mock implements PeopleLocalDataSource {}

class MockAppDatabase extends Mock {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockPeopleLocalDataSource mockDataSource;

  const tPersonId = 1;
  const tCountryId = 1;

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

  final tCountryModel = CountryModel(
    countryId: tCountryId,
    countryName: 'Jordan',
  );

  setUpAll(() {
    registerFallbackValue(tPersonModel);
  });

  setUp(() async {
    mockDataSource = MockPeopleLocalDataSource();

    await di.getIt.reset();
    di.getIt.registerSingleton<MockAppDatabase>(MockAppDatabase());
    di.getIt.registerSingleton<PeopleLocalDataSource>(mockDataSource);

    di.getIt.registerLazySingleton<PeopleRepos>(
      () => PeopleReposImp(di.getIt<PeopleLocalDataSource>()),
    );
    di.getIt.registerLazySingleton(
      () => IsNationalNoExistsUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton(
      () => AddPeopleUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton(
      () => UpdatePeopleUseCase(di.getIt<PeopleRepos>()),
    );
    di.getIt.registerLazySingleton(
      () => GetInfoByIdUseCase(di.getIt<PeopleRepos>()),
    );

    di.getIt.registerFactory<AddUpdateFormCubit>(
      () => AddUpdateFormCubit(
        di.getIt<IsNationalNoExistsUseCase>(),
        di.getIt<AddPeopleUseCase>(),
        di.getIt<UpdatePeopleUseCase>(),
        di.getIt<PeopleRepos>(),
        di.getIt<GetInfoByIdUseCase>(),
      ),
    );
  });

  tearDown(() async {
    await di.getIt.reset();
  });

  group('AddUpdatePeopleScreen / Form Cubit - Integration Tests', () {
    testWidgets('Happy Path - Add Form Cubit loads countries successfully', (
      WidgetTester tester,
    ) async {
      when(
        () => mockDataSource.getAllCountries(),
      ).thenAnswer((_) async => [tCountryModel]);

      final cubit = di.getIt<AddUpdateFormCubit>();
      await cubit.getAllCountries();

      expect(cubit.state.countryStatus.countries, isNotNull);
      expect(cubit.state.countryStatus.countries!.first.countryName, 'Jordan');
    });

    testWidgets(
      'Happy Path - Update Form Cubit loads existing person details successfully',
      (WidgetTester tester) async {
        when(
          () => mockDataSource.getAllCountries(),
        ).thenAnswer((_) async => [tCountryModel]);
        when(
          () => mockDataSource.getInfoById(personID: tPersonId),
        ).thenAnswer((_) async => tPersonModel);
        when(
          () => mockDataSource.getCountryNameById(countryId: tCountryId),
        ).thenAnswer((_) async => 'Jordan');

        final cubit = di.getIt<AddUpdateFormCubit>();
        cubit.initializeWithDataModeUpdate(
          personId: tPersonId,
          controllers: AddUpdatePeopleFormControllers(),
        );

        await cubit.stream.firstWhere(
          (state) => state.loadPersonStatus == RequestStatus.success,
        );

        expect(cubit.state.loadPersonStatus, RequestStatus.success);
        expect(cubit.state.firstName.value, 'John');
        expect(cubit.state.lastName.value, 'Doe');
      },
    );

    testWidgets(
      'DataSource Failure Flow - Sets loadPersonStatus failure when loading person fails',
      (WidgetTester tester) async {
        when(
          () => mockDataSource.getInfoById(personID: tPersonId),
        ).thenThrow(const DatabaseQueryException('Failed to load person.'));

        final cubit = di.getIt<AddUpdateFormCubit>();
        cubit.initializeWithDataModeUpdate(
          personId: tPersonId,
          controllers: AddUpdatePeopleFormControllers(),
        );

        await cubit.stream.firstWhere(
          (state) => state.loadPersonStatus == RequestStatus.failure,
        );

        expect(cubit.state.loadPersonStatus, RequestStatus.failure);
      },
    );
  });
}
