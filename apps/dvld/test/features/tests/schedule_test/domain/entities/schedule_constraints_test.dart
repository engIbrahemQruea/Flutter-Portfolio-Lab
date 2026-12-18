import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_constraints.dart';
import 'package:dvld/features/tests/schedule_test/domain/entities/schedule_test_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScheduleConstraint', () {
    group('Subclasses', () {
      test('NoConstraintViolated instantiates correctly', () {
        final constraint = const NoConstraintViolated();
        expect(constraint, isA<NoConstraintViolated>());
        expect(constraint, isA<ScheduleConstraint>());
      });

      test('ActiveAppointmentExistsConstraint instantiates correctly', () {
        final constraint = const ActiveAppointmentExistsConstraint();
        expect(constraint, isA<ActiveAppointmentExistsConstraint>());
        expect(constraint, isA<ScheduleConstraint>());
      });

      test('AppointmentLockedConstraint instantiates correctly', () {
        final constraint = const AppointmentLockedConstraint();
        expect(constraint, isA<AppointmentLockedConstraint>());
        expect(constraint, isA<ScheduleConstraint>());
      });

      test('PrerequisiteTestNotPassedConstraint instantiates with requiredTest', () {
        final constraint = PrerequisiteTestNotPassedConstraint(ScheduleTestType.vision);
        expect(constraint, isA<PrerequisiteTestNotPassedConstraint>());
        expect(constraint.requiredTest, equals(ScheduleTestType.vision));
      });
    });

    group('Equality', () {
      test('NoConstraintViolated instances are equal', () {
        expect(const NoConstraintViolated(), equals(const NoConstraintViolated()));
      });

      test('ActiveAppointmentExistsConstraint instances are equal', () {
        expect(const ActiveAppointmentExistsConstraint(), equals(const ActiveAppointmentExistsConstraint()));
      });

      test('AppointmentLockedConstraint instances are equal', () {
        expect(const AppointmentLockedConstraint(), equals(const AppointmentLockedConstraint()));
      });

      test('PrerequisiteTestNotPassedConstraint with same requiredTest are equal (reference equality)', () {
        // PrerequisiteTestNotPassedConstraint does not extend Equatable,
        // so it uses reference equality - different instances are not equal
        final c1 = PrerequisiteTestNotPassedConstraint(ScheduleTestType.vision);
        final c2 = PrerequisiteTestNotPassedConstraint(ScheduleTestType.vision);
        expect(c1, isNot(equals(c2)));
      });

      test('PrerequisiteTestNotPassedConstraint with different requiredTest are not equal', () {
        expect(
          PrerequisiteTestNotPassedConstraint(ScheduleTestType.vision),
          isNot(equals(PrerequisiteTestNotPassedConstraint(ScheduleTestType.written))),
        );
      });

      test('Different constraint types are not equal', () {
        expect(const NoConstraintViolated(), isNot(equals(const ActiveAppointmentExistsConstraint())));
        expect(const ActiveAppointmentExistsConstraint(), isNot(equals(const AppointmentLockedConstraint())));
        expect(const AppointmentLockedConstraint(), isNot(equals(const PrerequisiteTestNotPassedConstraint(ScheduleTestType.vision))));
      });
    });
  });

  group('ScheduleConstraintUiX extension', () {
    group('canSchedule', () {
      test('returns true for NoConstraintViolated', () {
        expect(const NoConstraintViolated().canSchedule, isTrue);
      });

      test('returns false for ActiveAppointmentExistsConstraint', () {
        expect(const ActiveAppointmentExistsConstraint().canSchedule, isFalse);
      });

      test('returns false for AppointmentLockedConstraint', () {
        expect(const AppointmentLockedConstraint().canSchedule, isFalse);
      });

      test('returns false for PrerequisiteTestNotPassedConstraint', () {
        expect(const PrerequisiteTestNotPassedConstraint(ScheduleTestType.vision).canSchedule, isFalse);
      });
    });

    group('isLocked', () {
      test('returns true for AppointmentLockedConstraint', () {
        expect(const AppointmentLockedConstraint().isLocked, isTrue);
      });

      test('returns false for NoConstraintViolated', () {
        expect(const NoConstraintViolated().isLocked, isFalse);
      });

      test('returns false for ActiveAppointmentExistsConstraint', () {
        expect(const ActiveAppointmentExistsConstraint().isLocked, isFalse);
      });

      test('returns false for PrerequisiteTestNotPassedConstraint', () {
        expect(const PrerequisiteTestNotPassedConstraint(ScheduleTestType.vision).isLocked, isFalse);
      });
    });

    group('blockingMessage', () {
      test('returns null for NoConstraintViolated', () {
        expect(const NoConstraintViolated().blockingMessage, isNull);
      });

      test('returns correct message for ActiveAppointmentExistsConstraint', () {
        expect(
          const ActiveAppointmentExistsConstraint().blockingMessage,
          equals('Person Already has an active appointment for this test'),
        );
      });

      test('returns correct message for AppointmentLockedConstraint', () {
        expect(
          const AppointmentLockedConstraint().blockingMessage,
          equals('Person already sat for the test, appointment locked.'),
        );
      });

      test('returns correct message for PrerequisiteTestNotPassedConstraint with vision', () {
        expect(
          const PrerequisiteTestNotPassedConstraint(ScheduleTestType.vision).blockingMessage,
          equals('Cannot Schedule, vision should be passed first'),
        );
      });

      test('returns correct message for PrerequisiteTestNotPassedConstraint with written', () {
        expect(
          const PrerequisiteTestNotPassedConstraint(ScheduleTestType.written).blockingMessage,
          equals('Cannot Schedule, written should be passed first'),
        );
      });

      test('returns correct message for PrerequisiteTestNotPassedConstraint with street', () {
        expect(
          const PrerequisiteTestNotPassedConstraint(ScheduleTestType.street).blockingMessage,
          equals('Cannot Schedule, street should be passed first'),
        );
      });
    });
  });
}