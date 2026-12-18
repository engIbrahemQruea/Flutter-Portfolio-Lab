import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PeopleEntity', () {
    group('Object Creation', () {
      test('creates instance with all required fields', () {
        final entity = PeopleEntity(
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

        expect(entity.nationalNo, equals('123456789'));
        expect(entity.firstName, equals('Ahmed'));
        expect(entity.secondName, equals('Mohammed'));
        expect(entity.lastName, equals('Saleh'));
        expect(entity.dateOfBirth, equals('2000-01-01'));
        expect(entity.gender, equals(1));
        expect(entity.address, equals('Ibb'));
        expect(entity.phone, equals('777123456'));
        expect(entity.nationalityCountryId, equals(1));
      });

      test('creates instance with all optional fields', () {
        final entity = PeopleEntity(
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
          imagePath: '/path/to/image.jpg',
        );

        expect(entity.personId, equals(1));
        expect(entity.thirdName, equals('Ali'));
        expect(entity.email, equals('ahmed@example.com'));
        expect(entity.imagePath, equals('/path/to/image.jpg'));
      });

      test('creates instance with null optional fields', () {
        final entity = PeopleEntity(
          personId: null,
          nationalNo: '123456789',
          firstName: 'Ahmed',
          secondName: 'Mohammed',
          thirdName: null,
          lastName: 'Saleh',
          dateOfBirth: '2000-01-01',
          gender: 1,
          address: 'Ibb',
          phone: '777123456',
          email: null,
          nationalityCountryId: 1,
          imagePath: null,
        );

        expect(entity.personId, isNull);
        expect(entity.thirdName, isNull);
        expect(entity.email, isNull);
        expect(entity.imagePath, isNull);
      });
    });

    group('Equatable', () {
      test('two instances with identical properties are equal', () {
        final entity1 = PeopleEntity(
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
          imagePath: '/path/to/image.jpg',
        );

        final entity2 = PeopleEntity(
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
          imagePath: '/path/to/image.jpg',
        );

        expect(entity1, equals(entity2));
      });

      test('instances differing in one property are not equal', () {
        final entity1 = PeopleEntity(
          personId: 1,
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

        final entity2 = PeopleEntity(
          personId: 2,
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

        expect(entity1, isNot(equals(entity2)));
      });

      test('instances differing in optional property are not equal', () {
        final entity1 = PeopleEntity(
          personId: 1,
          nationalNo: '123456789',
          firstName: 'Ahmed',
          secondName: 'Mohammed',
          lastName: 'Saleh',
          dateOfBirth: '2000-01-01',
          gender: 1,
          address: 'Ibb',
          phone: '777123456',
          nationalityCountryId: 1,
          email: 'ahmed@example.com',
        );

        final entity2 = PeopleEntity(
          personId: 1,
          nationalNo: '123456789',
          firstName: 'Ahmed',
          secondName: 'Mohammed',
          lastName: 'Saleh',
          dateOfBirth: '2000-01-01',
          gender: 1,
          address: 'Ibb',
          phone: '777123456',
          nationalityCountryId: 1,
          email: null,
        );

        expect(entity1, isNot(equals(entity2)));
      });

      test('props contains all properties in correct order', () {
        final entity = PeopleEntity(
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
          imagePath: '/path/to/image.jpg',
        );

        expect(entity.props, equals([
          1,
          '123456789',
          'Ahmed',
          'Mohammed',
          'Ali',
          'Saleh',
          '2000-01-01',
          1,
          'Ibb',
          '777123456',
          'ahmed@example.com',
          1,
          '/path/to/image.jpg',
        ]));
      });

      test('props contains null values for optional fields when null', () {
        final entity = PeopleEntity(
          personId: null,
          nationalNo: '123456789',
          firstName: 'Ahmed',
          secondName: 'Mohammed',
          thirdName: null,
          lastName: 'Saleh',
          dateOfBirth: '2000-01-01',
          gender: 1,
          address: 'Ibb',
          phone: '777123456',
          email: null,
          nationalityCountryId: 1,
          imagePath: null,
        );

        expect(entity.props, containsAll([null, null, null, null]));
      });
    });

    group('fullName getter', () {
      test('returns full name with all four name parts', () {
        final entity = PeopleEntity(
          nationalNo: '123456789',
          firstName: 'Ahmed',
          secondName: 'Mohammed',
          thirdName: 'Ali',
          lastName: 'Saleh',
          dateOfBirth: '2000-01-01',
          gender: 1,
          address: 'Ibb',
          phone: '777123456',
          nationalityCountryId: 1,
        );

        expect(entity.fullName, equals('Ahmed Mohammed Ali Saleh'));
      });

      test('returns full name without thirdName when null', () {
        final entity = PeopleEntity(
          nationalNo: '123456789',
          firstName: 'Ahmed',
          secondName: 'Mohammed',
          thirdName: null,
          lastName: 'Saleh',
          dateOfBirth: '2000-01-01',
          gender: 1,
          address: 'Ibb',
          phone: '777123456',
          nationalityCountryId: 1,
        );

        expect(entity.fullName, equals('Ahmed Mohammed Saleh'));
      });

      test('returns full name without thirdName when empty string', () {
        final entity = PeopleEntity(
          nationalNo: '123456789',
          firstName: 'Ahmed',
          secondName: 'Mohammed',
          thirdName: '',
          lastName: 'Saleh',
          dateOfBirth: '2000-01-01',
          gender: 1,
          address: 'Ibb',
          phone: '777123456',
          nationalityCountryId: 1,
        );

        expect(entity.fullName, equals('Ahmed Mohammed Saleh'));
      });

      test('handles single name parts', () {
        final entity = PeopleEntity(
          nationalNo: '123456789',
          firstName: 'Ahmed',
          secondName: '',
          thirdName: null,
          lastName: 'Saleh',
          dateOfBirth: '2000-01-01',
          gender: 1,
          address: 'Ibb',
          phone: '777123456',
          nationalityCountryId: 1,
        );

        expect(entity.fullName, equals('Ahmed Saleh'));
      });
    });

    group('copyWith', () {
      test('copyWith method does not exist - skipping', () {
        // PeopleEntity does not have a copyWith method
        // This test documents the absence of the method
        expect(true, isTrue);
      });
    });
  });
}