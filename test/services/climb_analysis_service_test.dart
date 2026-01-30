import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:zwiftdataviewer/models/climb_analysis.dart';
import 'package:zwiftdataviewer/utils/database/services/climb_analysis_service.dart';

import '../helpers/mock_database_helper.dart';
import '../helpers/test_data.dart';

void main() {
  late MockDatabaseHelper mockDbHelper;
  late MockDatabase mockDb;
  late ClimbAnalysisService service;

  setUp(() {
    mockDbHelper = MockDatabaseHelper();
    mockDb = MockDatabase();
    when(() => mockDbHelper.database).thenAnswer((_) async => mockDb);
    service = ClimbAnalysisService(databaseHelper: mockDbHelper);
  });

  group('saveClimbAnalysis', () {
    test('inserts a valid analysis', () async {
      final analysis = ActivityClimbAnalysis(
        activityId: 100,
        totalClimbs: 3,
        totalElevationGain: 1500.0,
        climbs: [],
        analyzedAt: DateTime.parse('2025-01-15T12:00:00.000Z'),
      );

      when(() => mockDb.insert(
            any(),
            any(),
            conflictAlgorithm: any(named: 'conflictAlgorithm'),
          )).thenAnswer((_) async => 1);

      await service.saveClimbAnalysis(analysis);

      verify(() => mockDb.insert(
            'climb_analysis',
            any(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          )).called(1);
    });
  });

  group('getClimbAnalysisByActivityId', () {
    test('returns analysis when found', () async {
      when(() => mockDb.query(
            any(),
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
            limit: any(named: 'limit'),
          )).thenAnswer((_) async => [makeClimbAnalysisMap(activityId: 100)]);

      final result = await service.getClimbAnalysisByActivityId(100);

      expect(result, isNotNull);
      expect(result!.activityId, 100);
      expect(result.totalClimbs, 3);
      expect(result.totalElevationGain, 1500.0);
    });

    test('returns null when not found', () async {
      when(() => mockDb.query(
            any(),
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
            limit: any(named: 'limit'),
          )).thenAnswer((_) async => []);

      final result = await service.getClimbAnalysisByActivityId(999);
      expect(result, isNull);
    });
  });

  group('hasClimbAnalysis', () {
    test('returns true when analysis exists', () async {
      when(() => mockDb.query(
            any(),
            columns: any(named: 'columns'),
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
            limit: any(named: 'limit'),
          )).thenAnswer((_) async => [
            {'id': 1}
          ]);

      expect(await service.hasClimbAnalysis(100), isTrue);
    });

    test('returns false when no analysis', () async {
      when(() => mockDb.query(
            any(),
            columns: any(named: 'columns'),
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
            limit: any(named: 'limit'),
          )).thenAnswer((_) async => []);

      expect(await service.hasClimbAnalysis(999), isFalse);
    });
  });

  group('deleteClimbAnalysis', () {
    test('deletes for activity ID', () async {
      when(() => mockDb.delete(
            any(),
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
          )).thenAnswer((_) async => 1);

      await service.deleteClimbAnalysis(100);

      verify(() => mockDb.delete(
            'climb_analysis',
            where: 'activity_id = ?',
            whereArgs: [100],
          )).called(1);
    });
  });

  group('getAnalysisCount', () {
    test('returns correct count', () async {
      when(() => mockDb.rawQuery(any())).thenAnswer((_) async => [
            {'COUNT(*)': 5}
          ]);

      final result = await service.getAnalysisCount();
      expect(result, 5);
    });

    test('returns zero on error', () async {
      when(() => mockDb.rawQuery(any()))
          .thenThrow(Exception('database error'));

      final result = await service.getAnalysisCount();
      expect(result, 0);
    });
  });

  group('getAllClimbAnalyses', () {
    test('returns list of analyses', () async {
      when(() => mockDb.query(
            any(),
            orderBy: any(named: 'orderBy'),
          )).thenAnswer((_) async => [
            makeClimbAnalysisMap(activityId: 100),
            makeClimbAnalysisMap(id: 2, activityId: 101, totalClimbs: 5),
          ]);

      final result = await service.getAllClimbAnalyses();
      expect(result, hasLength(2));
      expect(result[0].activityId, 100);
      expect(result[1].activityId, 101);
    });

    test('returns empty list on error', () async {
      when(() => mockDb.query(
            any(),
            orderBy: any(named: 'orderBy'),
          )).thenThrow(Exception('database error'));

      final result = await service.getAllClimbAnalyses();
      expect(result, isEmpty);
    });
  });
}
