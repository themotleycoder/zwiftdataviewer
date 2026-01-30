import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zwiftdataviewer/utils/database/services/segment_effort_service.dart';

import '../helpers/mock_database_helper.dart';
import '../helpers/test_data.dart';

void main() {
  late MockDatabaseHelper mockDbHelper;
  late MockDatabase mockDb;
  late SegmentEffortService service;

  setUp(() {
    mockDbHelper = MockDatabaseHelper();
    mockDb = MockDatabase();
    when(() => mockDbHelper.database).thenAnswer((_) async => mockDb);
    service = SegmentEffortService(databaseHelper: mockDbHelper);
  });

  group('getSegmentEffortsForActivity', () {
    test('returns empty list when no efforts exist', () async {
      when(() => mockDb.query(
            'segment_efforts',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
            orderBy: any(named: 'orderBy'),
          )).thenAnswer((_) async => []);

      final result = await service.getSegmentEffortsForActivity(100);
      expect(result, isEmpty);
    });

    test('maps database rows to ExtendedSegmentEffort list', () async {
      when(() => mockDb.query(
            'segment_efforts',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
            orderBy: any(named: 'orderBy'),
          )).thenAnswer((_) async => [
            makeSegmentEffortMap(id: 1, activityId: 100, segmentId: 200),
            makeSegmentEffortMap(
                id: 2, activityId: 100, segmentId: 201, segmentName: 'Sprint'),
          ]);

      final result = await service.getSegmentEffortsForActivity(100);

      expect(result, hasLength(2));
      expect(result[0].activityId, 100);
      expect(result[1].activityId, 100);
    });
  });

  group('getUniqueSegments', () {
    test('returns aggregated segment data', () async {
      when(() => mockDb.rawQuery(any())).thenAnswer((_) async => [
            {
              'segment_id': 200,
              'segment_name': 'Alpe du Zwift',
              'best_time': 3000,
              'effort_count': 5,
              'best_pr_rank': 1,
              'average_grade': 8.5,
              'climb_category': 1,
            },
          ]);

      final result = await service.getUniqueSegments();
      expect(result, hasLength(1));
      expect(result[0]['segment_name'], 'Alpe du Zwift');
      expect(result[0]['effort_count'], 5);
    });

    test('returns empty list when no segments exist', () async {
      when(() => mockDb.rawQuery(any())).thenAnswer((_) async => []);

      final result = await service.getUniqueSegments();
      expect(result, isEmpty);
    });
  });

  group('deleteSegmentEffortsForActivity', () {
    test('returns deleted count', () async {
      when(() => mockDb.delete(
            'segment_efforts',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
          )).thenAnswer((_) async => 3);

      final result = await service.deleteSegmentEffortsForActivity(100);
      expect(result, 3);
    });
  });

  group('getBestEffortForSegment', () {
    test('returns the fastest effort', () async {
      when(() => mockDb.query(
            'segment_efforts',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
            orderBy: any(named: 'orderBy'),
            limit: any(named: 'limit'),
          )).thenAnswer((_) async => [
            makeSegmentEffortMap(elapsedTime: 2500),
          ]);

      final result = await service.getBestEffortForSegment(200);
      expect(result, isNotNull);
      expect(result!.elapsedTime, 2500);
    });

    test('returns null when no efforts exist', () async {
      when(() => mockDb.query(
            'segment_efforts',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
            orderBy: any(named: 'orderBy'),
            limit: any(named: 'limit'),
          )).thenAnswer((_) async => []);

      final result = await service.getBestEffortForSegment(999);
      expect(result, isNull);
    });
  });

  group('getSegmentEffortsStatistics', () {
    test('returns computed stats', () async {
      when(() => mockDb.rawQuery(any(), any())).thenAnswer((_) async => [
            {
              'count': 5,
              'best_time': 2500,
              'average_time': 3000.0,
              'worst_time': 3600,
              'first_attempt': '2025-01-01T10:00:00Z',
              'last_attempt': '2025-01-15T10:00:00Z',
              'average_power': 250.0,
              'max_average_power': 280.0,
              'average_heartrate': 155.0,
              'max_average_heartrate': 170.0,
            },
          ]);

      final result = await service.getSegmentEffortsStatistics(200);
      expect(result['count'], 5);
      expect(result['best_time'], 2500);
      expect(result['average_power'], 250.0);
    });

    test('returns empty map when no stats', () async {
      when(() => mockDb.rawQuery(any(), any())).thenAnswer((_) async => []);

      final result = await service.getSegmentEffortsStatistics(999);
      expect(result, isEmpty);
    });
  });

  group('getSegmentEffortsCount', () {
    test('returns correct count', () async {
      when(() => mockDb.rawQuery(any(), any())).thenAnswer((_) async => [
            {'COUNT(*)': 7}
          ]);

      final result = await service.getSegmentEffortsCount(200);
      expect(result, 7);
    });
  });
}
