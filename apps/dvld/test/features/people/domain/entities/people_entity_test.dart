import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late PeopleEntity person;

  setUp(() {
    person = const PeopleEntity(
      personId: 1,
      nationalNo: '123456789',
      firstName: 'Ahmed',
      secondName: 'Mohammed',
      thirdName: 'Ali',
      lastName: 'Saleh',
      dateOfBirth: '2000-01-01',
      gender: 1,
      address: 'Ibb',
      phone: '777123456',
      email: 'ahmed@example.com',
      nationalityCountryId: 1,
      imagePath: 'images/ahmed.png',
    );
  });

  group('PeopleEntity', () {
    test('should create an instance with the provided values', () {
      expect(person.personId, 1);
      expect(person.nationalNo, '123456789');
      expect(person.firstName, 'Ahmed');
      expect(person.secondName, 'Mohammed');
      expect(person.thirdName, 'Ali');
      expect(person.lastName, 'Saleh');
      expect(person.dateOfBirth, '2000-01-01');
      expect(person.gender, 1);
      expect(person.address, 'Ibb');
      expect(person.phone, '777123456');
      expect(person.email, 'ahmed@example.com');
      expect(person.nationalityCountryId, 1);
      expect(person.imagePath, 'images/ahmed.png');
    });

    test('should use null for optional values when they are not provided', () {
      const result = PeopleEntity(
        nationalNo: '123456789',
        firstName: 'Ahmed',
        secondName: 'Mohammed',
        lastName: 'Saleh',
        dateOfBirth: '2000-01-01',
        gender: 1,
        address: 'Ibb',
        phone: '777123456',
        nationalityCountryId: 1,
      );

      expect(result.personId, isNull);
      expect(result.thirdName, isNull);
      expect(result.email, isNull);
      expect(result.imagePath, isNull);
    });

    group('fullName', () {
      test('should return the full name when thirdName is provided', () {
        expect(person.fullName, 'Ahmed Mohammed Ali Saleh');
      });

      test('should return the full name when thirdName is null', () {
        const result = PeopleEntity(
          nationalNo: '123456789',
          firstName: 'Ahmed',
          secondName: 'Mohammed',
          lastName: 'Saleh',
          dateOfBirth: '2000-01-01',
          gender: 1,
          address: 'Ibb',
          phone: '777123456',
          nationalityCountryId: 1,
        );

        expect(result.fullName, 'Ahmed Mohammed Saleh');
      });
    });

    group('Equatable', () {
      test('should consider two entities equal when all properties match', () {
        const anotherPerson = PeopleEntity(
          personId: 1,
          nationalNo: '123456789',
          firstName: 'Ahmed',
          secondName: 'Mohammed',
          thirdName: 'Ali',
          lastName: 'Saleh',
          dateOfBirth: '2000-01-01',
          gender: 1,
          address: 'Ibb',
          phone: '777123456',
          email: 'ahmed@example.com',
          nationalityCountryId: 1,
          imagePath: 'images/ahmed.png',
        );

        expect(person, equals(anotherPerson));
      });

      test(
        'should consider two entities not equal when a property differs',
        () {
          const anotherPerson = PeopleEntity(
            personId: 2,
            nationalNo: '123456789',
            firstName: 'Ahmed',
            secondName: 'Mohammed',
            thirdName: 'Ali',
            lastName: 'Saleh',
            dateOfBirth: '2000-01-01',
            gender: 1,
            address: 'Ibb',
            phone: '777123456',
            email: 'ahmed@example.com',
            nationalityCountryId: 1,
            imagePath: 'images/ahmed.png',
          );

          expect(person, isNot(equals(anotherPerson)));
        },
      );
    });
  });
}
