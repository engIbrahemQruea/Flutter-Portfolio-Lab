import 'package:dvld/core/database/app_database.dart';
import 'package:dvld/core/error/database_error_mapper.dart';
import 'package:dvld/features/dashboard/data/models/dashboard_summary_model.dart';
import 'package:sqflite/sqflite.dart';

class DashboardLocalDataSource {
  DashboardLocalDataSource(this.appDatabase);

  final AppDatabase appDatabase;

  Future<T> _guard<T>(
    Future<T> Function() action, {
    required String fallbackMessage,
  }) async {
    try {
      return await action();
    } catch (error) {
      throw DatabaseErrorMapper.map(error, fallbackMessage: fallbackMessage);
    }
  }

  Future<int> _getCount(Database db, String tableName) async {
    final result = await db.rawQuery('SELECT COUNT(*) FROM $tableName');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<Map<int, int>> _getGroupedCounts(
    Database db,
    String tableName,
    String groupColumn,
  ) async {
    try {
      final result = await db.rawQuery(
        'SELECT $groupColumn, COUNT(*) as cnt FROM $tableName GROUP BY $groupColumn',
      );
      final map = <int, int>{};
      for (final row in result) {
        final key = row[groupColumn] as int?;
        final count = row['cnt'] as int?;
        if (key != null && count != null) {
          map[key] = count;
        }
      }
      return map;
    } catch (_) {
      return {};
    }
  }

  Future<DashboardSummaryModel> getDashboardSummary() {
    return _guard(() async {
      final db = await appDatabase.database;

      final totalPeople = await _getCount(db, 'people');
      final totalApplications = await _getCount(db, 'applications');
      final totalDrivers = await _getCount(db, 'Drivers');
      final totalLicenses = await _getCount(db, 'licenses');
      final totalTests = await _getCount(db, 'tests');
      final totalUsers = await _getCount(db, 'users');

      final applicationsByStatus = await _getGroupedCounts(
        db,
        'applications',
        'application_status',
      );
      final applicationsByType = await _getGroupedCounts(
        db,
        'applications',
        'application_type_id',
      );
      final testsByResult = await _getGroupedCounts(
        db,
        'tests',
        'test_result',
      );
      final licensesByClass = await _getGroupedCounts(
        db,
        'licenses',
        'license_class',
      );

      List<DashboardApplicationModel> recentApps = [];
      try {
        final appMaps = await db.query(
          'applications',
          orderBy: 'application_date DESC',
          limit: 5,
        );
        recentApps = appMaps.map(DashboardApplicationModel.fromMap).toList();
      } catch (_) {}

      List<DashboardLicenseModel> recentLic = [];
      try {
        final licMaps = await db.query(
          'licenses',
          orderBy: 'issue_date DESC',
          limit: 5,
        );
        recentLic = licMaps.map(DashboardLicenseModel.fromMap).toList();
      } catch (_) {}

      return DashboardSummaryModel(
        totalPeople: totalPeople,
        totalApplications: totalApplications,
        totalDrivers: totalDrivers,
        totalLicenses: totalLicenses,
        totalTests: totalTests,
        totalUsers: totalUsers,
        applicationsByStatus: applicationsByStatus,
        applicationsByType: applicationsByType,
        testsByResult: testsByResult,
        licensesByClass: licensesByClass,
        recentApplications: recentApps,
        recentLicenses: recentLic,
      );
    }, fallbackMessage: 'Failed to load dashboard summary data.');
  }
}
