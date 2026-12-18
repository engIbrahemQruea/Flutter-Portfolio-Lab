import 'package:dvld/features/applications/application_types/application_types_helper/enum_application_types.dart';
import 'package:dvld/features/licenses/licenses_core/domain/entities/issue_reason.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IssueReason', () {
    group('Enum Values', () {
      test('firstTime has correct value and labels', () {
        expect(IssueReason.firstTime.value, equals(1));
        expect(IssueReason.firstTime.labelAr, equals('إصدار لأول مرة'));
        expect(IssueReason.firstTime.labelEn, equals('First Time'));
      });

      test('renew has correct value and labels', () {
        expect(IssueReason.renew.value, equals(2));
        expect(IssueReason.renew.labelAr, equals('تجديد رخصة'));
        expect(IssueReason.renew.labelEn, equals('Renew'));
      });

      test('replacementForDamaged has correct value and labels', () {
        expect(IssueReason.replacementForDamaged.value, equals(3));
        expect(IssueReason.replacementForDamaged.labelAr, equals('بدل تالف'));
        expect(IssueReason.replacementForDamaged.labelEn, equals('Replacement for Damaged'));
      });

      test('replacementForLost has correct value and labels', () {
        expect(IssueReason.replacementForLost.value, equals(4));
        expect(IssueReason.replacementForLost.labelAr, equals('بدل ضائع'));
        expect(IssueReason.replacementForLost.labelEn, equals('Replacement for Lost'));
      });
    });

    group('fromValue factory', () {
      test('returns firstTime for value 1', () {
        final result = IssueReason.fromValue(1);
        expect(result, equals(IssueReason.firstTime));
      });

      test('returns renew for value 2', () {
        final result = IssueReason.fromValue(2);
        expect(result, equals(IssueReason.renew));
      });

      test('returns replacementForDamaged for value 3', () {
        final result = IssueReason.fromValue(3);
        expect(result, equals(IssueReason.replacementForDamaged));
      });

      test('returns replacementForLost for value 4', () {
        final result = IssueReason.fromValue(4);
        expect(result, equals(IssueReason.replacementForLost));
      });

      test('throws ArgumentError for invalid value', () {
        expect(() => IssueReason.fromValue(0), throwsArgumentError);
        expect(() => IssueReason.fromValue(5), throwsArgumentError);
        expect(() => IssueReason.fromValue(-1), throwsArgumentError);
      });

      test('throws ArgumentError with descriptive message', () {
        try {
          IssueReason.fromValue(99);
        } catch (e) {
          expect(e, isA<ArgumentError>());
          expect(e.toString(), contains('Unknown IssueReason value: 99'));
        }
      });
    });

    group('ReplacementTypeMapping extension', () {
      test('replacementForDamaged maps to correct application type', () {
        expect(
          IssueReason.replacementForDamaged.applicationType,
          equals(EnumApplicationTypes.replacementForDamagedLocalDrivingLicense),
        );
      });

      test('replacementForLost maps to correct application type', () {
        expect(
          IssueReason.replacementForLost.applicationType,
          equals(EnumApplicationTypes.replacementForLostLocalDrivingLicense),
        );
      });

      test('firstTime throws StateError', () {
        expect(
          () => IssueReason.firstTime.applicationType,
          throwsStateError,
        );
      });

      test('renew throws StateError', () {
        expect(
          () => IssueReason.renew.applicationType,
          throwsStateError,
        );
      });
    });

    group('Equality', () {
      test('identical values are equal', () {
        expect(IssueReason.firstTime, equals(IssueReason.firstTime));
        expect(IssueReason.renew, equals(IssueReason.renew));
        expect(IssueReason.replacementForDamaged, equals(IssueReason.replacementForDamaged));
        expect(IssueReason.replacementForLost, equals(IssueReason.replacementForLost));
      });

      test('different values are not equal', () {
        expect(IssueReason.firstTime, isNot(equals(IssueReason.renew)));
        expect(IssueReason.renew, isNot(equals(IssueReason.replacementForDamaged)));
        expect(IssueReason.replacementForDamaged, isNot(equals(IssueReason.replacementForLost)));
        expect(IssueReason.replacementForLost, isNot(equals(IssueReason.firstTime)));
      });
    });
  });
}