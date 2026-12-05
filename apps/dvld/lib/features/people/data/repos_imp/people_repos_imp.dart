// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dartz/dartz.dart';
import 'package:dvld/core/error/error_handler.dart';
import 'package:dvld/core/error/repository_guard.dart';
import 'package:dvld/features/people/data/data_sources/local_data_sources/local_data_source.dart';
import 'package:dvld/features/people/data/models/people_models.dart';
import 'package:dvld/features/people/domain/entities/county_entity.dart';
import 'package:dvld/features/people/domain/entities/people_entity.dart';
import 'package:dvld/features/people/domain/repos/people_repos.dart';

class PeopleReposImp extends PeopleRepos {
  PeopleReposImp(this._dbHelper);

  final PeopleLocalDataSource _dbHelper;

  @override
  Future<Either<Failure, List<PeopleEntity>>> getListPeople() {
    return RepositoryGuard.run(() async {
      final peopleListModels = await _dbHelper.getListPeople();
      return peopleListModels.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, List<PeopleEntity>>> getPeopleByFirstName({
    required String firstName,
  }) {
    return RepositoryGuard.run(() async {
      final peopleResult = await _dbHelper.getPeopleByFirstName(
        firstName: firstName,
      );
      return peopleResult.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, List<PeopleEntity>>> getPeopleById({
    required int personID,
  }) {
    return RepositoryGuard.run(() async {
      final peopleResult = await _dbHelper.getPeopleById(personID: personID);
      return peopleResult.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, List<PeopleEntity>>> getPeopleByNationalNo({
    required String nationalNo,
  }) {
    return RepositoryGuard.run(() async {
      final peopleResult = await _dbHelper.getPeopleByNationalNo(
        nationalNo: nationalNo,
      );
      return peopleResult.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, bool>> addPeople({
    required PeopleEntity peopleEntity,
  }) async {
    return RepositoryGuard.run(() async {
      final peopleModel = PeopleModels.fromEntity(peopleEntity);
      final newPeopleId = await _dbHelper.addNewPeople(peopleModel);
      return newPeopleId > 0;
    });
  }

  @override
  Future<Either<Failure, bool>> updatePeople({
    required PeopleEntity peopleEntity,
  }) {
    return RepositoryGuard.run(() async {
      final peopleModel = PeopleModels.fromEntity(peopleEntity);
      final updatedRows = await _dbHelper.updatePeople(peopleModel);
      return updatedRows > 0;
    });
  }

  @override
  Future<Either<Failure, PeopleEntity?>> getInfoPeopleById({
    required int personID,
  }) {
    return RepositoryGuard.run(() async {
      final peopleModel = await _dbHelper.getInfoById(personID: personID);
      return peopleModel?.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, PeopleEntity?>> getInfoByNationalNo({
    required String nationalNo,
  }) {
    return RepositoryGuard.run(() async {
      final peopleModel = await _dbHelper.getInfoByNationalNo(
        nationalNo: nationalNo,
      );
      return peopleModel?.mapToEntity();
    });
  }

  @override
  Future<Either<Failure, bool>> isNationalNoExists({
    required String nationalNo,
  }) {
    return RepositoryGuard.run(() async {
      return _dbHelper.isNationalNoExists(nationalNo: nationalNo);
    });
  }

  @override
  Future<Either<Failure, bool>> deletePeople({required int personID}) {
    return RepositoryGuard.run(() async {
      return _dbHelper.deletePeople(personID: personID);
    });
  }

  /// Country Repo Impl

  @override
  Future<Either<Failure, List<CountyEntity>>> getAllCountries() {
    return RepositoryGuard.run(() async {
      final listModelCountries = await _dbHelper.getAllCountries();
      return listModelCountries.map((model) => model.mapToEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, int?>> getCountryIdByName({
    required String countryName,
  }) {
    return RepositoryGuard.run(() async {
      return _dbHelper.getCountryIdByName(countryName: countryName);
    });
  }

  @override
  Future<Either<Failure, String?>> getCountryNameById({
    required int countryId,
  }) {
    return RepositoryGuard.run(() async {
      return _dbHelper.getCountryNameById(countryId: countryId);
    });
  }
}
