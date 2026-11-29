import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/features/people/data/data_sources/local_data_sources/people_table.dart';
import 'package:dvld/features/people/data/models/country_model.dart';
import 'package:dvld/features/people/data/models/people_models.dart';

class PeopleLocalDataSource {
  PeopleLocalDataSource(this.appDatabase);

  final AppDatabase appDatabase;

  Future<List<PeopleModels>> getListPeople() async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query(PersonTable.tableName);
      return maps.map(PeopleModels.fromJson).toList();
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to load people list.',
      );
    }
  }

  Future<List<PeopleModels>> getPeopleById({required int personID}) async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query(
        PersonTable.tableName,
        where: 'CAST(${PersonTable.colId} AS TEXT) LIKE ?',
        whereArgs: ['%$personID%'],
      );
      return maps.map(PeopleModels.fromJson).toList();
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to search people by ID.',
      );
    }
  }

  Future<List<PeopleModels>> getPeopleByNationalNo({
    required String nationalNo,
  }) async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query(
        PersonTable.tableName,
        where: '${PersonTable.colNationalNo} LIKE ?',
        whereArgs: ['%$nationalNo%'],
      );
      return maps.map(PeopleModels.fromJson).toList();
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to search people by national number.',
      );
    }
  }

  Future<List<PeopleModels>> getPeopleByFirstName({
    required String firstName,
  }) async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query(
        PersonTable.tableName,
        where: '${PersonTable.colFirstName} LIKE ?',
        whereArgs: ['%$firstName%'],
      );
      return maps.map(PeopleModels.fromJson).toList();
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to search people by first name.',
      );
    }
  }

  Future<bool> deletePeople({required int personID}) async {
    try {
      final db = await appDatabase.database;
      final deletedRows = await db.delete(
        PersonTable.tableName,
        where: '${PersonTable.colId} = ?',
        whereArgs: [personID],
      );
      return deletedRows > 0;
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to delete person.',
      );
    }
  }

  /// Add / Update People
  Future<int> addNewPeople(PeopleModels peopleModels) async {
    try {
      final db = await appDatabase.database;
      return await db.insert(PersonTable.tableName, peopleModels.toJson());
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to add new person.',
      );
    }
  }

  Future<int> updatePeople(PeopleModels peopleModels) async {
    try {
      final db = await appDatabase.database;
      return await db.update(
        PersonTable.tableName,
        peopleModels.toJson(),
        where: '${PersonTable.colId} = ?',
        whereArgs: [peopleModels.personId],
      );
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to update person.',
      );
    }
  }

  Future<PeopleModels?> getInfoById({required int personID}) async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query(
        PersonTable.tableName,
        where: '${PersonTable.colId} = ?',
        whereArgs: [personID],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return PeopleModels.fromJson(maps.first);
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to fetch person details by ID.',
      );
    }
  }

  Future<PeopleModels?> getInfoByNationalNo({
    required String nationalNo,
  }) async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query(
        PersonTable.tableName,
        where: '${PersonTable.colNationalNo} = ?',
        whereArgs: [nationalNo],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return PeopleModels.fromJson(maps.first);
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to fetch person details by national number.',
      );
    }
  }

  Future<bool> isNationalNoExists({required String nationalNo}) async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query(
        PersonTable.tableName,
        where: '${PersonTable.colNationalNo} = ?',
        whereArgs: [nationalNo],
        limit: 1,
      );
      return maps.isNotEmpty;
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to check national number existence.',
      );
    }
  }

  /// Country Queries
  Future<List<CountryModel>> getAllCountries() async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query(CountryTable.tableName);
      return maps.map(CountryModel.fromJson).toList();
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to load countries.',
      );
    }
  }

  Future<String?> getCountryNameById({required int countryId}) async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query(
        CountryTable.tableName,
        where: '${CountryTable.colId} = ?',
        whereArgs: [countryId],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return maps.first[CountryTable.colName] as String?;
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to fetch country name.',
      );
    }
  }

  Future<int?> getCountryIdByName({required String countryName}) async {
    try {
      final db = await appDatabase.database;
      final maps = await db.query(
        CountryTable.tableName,
        where: '${CountryTable.colName} = ?',
        whereArgs: [countryName],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return maps.first[CountryTable.colId] as int?;
    } catch (error) {
      throw DatabaseErrorMapper.map(
        error,
        fallbackMessage: 'Failed to fetch country ID.',
      );
    }
  }
}
