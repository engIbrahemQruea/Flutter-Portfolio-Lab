import 'package:bloc_test/bloc_test.dart';
import 'package:dvld/features/licenses/licenses_core/ui/license_history_screen/ui/logic/cubit/person_license_history_screen_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late PersonLicenseHistoryScreenCubit cubit;

  setUp(() {
    cubit = PersonLicenseHistoryScreenCubit();
  });

  tearDown(() {
    cubit.close();
  });

  group('PersonLicenseHistoryScreenCubit', () {
    group('Initial State', () {
      test('initial state is PersonLicenseHistoryScreenCubitInitial', () {
        expect(cubit.state, isA<PersonLicenseHistoryScreenCubitInitial>());
      });
    });

    group('onPersonSelected', () {
      blocTest<PersonLicenseHistoryScreenCubit, PersonLicenseHistoryScreenCubitState>(
        'emits PersonNoSelectedLicenseHistoryScreenCubit when personId <= 0',
        build: () => PersonLicenseHistoryScreenCubit(),
        act: (cubit) => cubit.onPersonSelected(0),
        expect: () => [
          isA<PersonNoSelectedLicenseHistoryScreenCubit>(),
        ],
      );

      blocTest<PersonLicenseHistoryScreenCubit, PersonLicenseHistoryScreenCubitState>(
        'emits PersonNoSelectedLicenseHistoryScreenCubit when personId is negative',
        build: () => PersonLicenseHistoryScreenCubit(),
        act: (cubit) => cubit.onPersonSelected(-1),
        expect: () => [
          isA<PersonNoSelectedLicenseHistoryScreenCubit>(),
        ],
      );

      blocTest<PersonLicenseHistoryScreenCubit, PersonLicenseHistoryScreenCubitState>(
        'emits PersonSelectedLicenseHistoryScreenCubit with correct personId',
        build: () => PersonLicenseHistoryScreenCubit(),
        act: (cubit) => cubit.onPersonSelected(5),
        expect: () => [
          isA<PersonSelectedLicenseHistoryScreenCubit>().having(
            (s) => s.personId,
            'personId',
            5,
          ),
        ],
      );

      blocTest<PersonLicenseHistoryScreenCubit, PersonLicenseHistoryScreenCubitState>(
        'emits PersonSelectedLicenseHistoryScreenCubit with correct personId for positive value',
        build: () => PersonLicenseHistoryScreenCubit(),
        act: (cubit) => cubit.onPersonSelected(42),
        expect: () => [
          isA<PersonSelectedLicenseHistoryScreenCubit>().having(
            (s) => s.personId,
            'personId',
            42,
          ),
        ],
      );
    });
  });
}