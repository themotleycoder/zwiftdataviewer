import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:zwiftdataviewer/utils/database/services/activity_service.dart';

import '../helpers/mock_database_helper.dart';
import '../helpers/test_data.dart';

void main() {
  late MockDatabaseHelper mockDbHelper;
  late MockDatabase mockDb;
  late MockTransaction mockTxn;
  late MockSegmentEffortService mockSegmentService;
  late ActivityService service;

  setUp(() {
    mockDbHelper = MockDatabaseHelper();
    mockDb = MockDatabase();
    mockTxn = MockTransaction();
    mockSegmentService = MockSegmentEffortService();
    when(() => mockDbHelper.database).thenAnswer((_) async => mockDb);

    service = ActivityService(
      databaseHelper: mockDbHelper,
      segmentEffortService: mockSegmentService,
    );
  });

  group('getActivityDetail', () {
    test('returns null when no detail exists', () async {
      when(() => mockDb.query(
            'activity_details',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
          )).thenAnswer((_) async => []);

      final result = await service.getActivityDetail(999);
      expect(result, isNull);
    });

    test('returns activity detail with segment efforts', () async {
      when(() => mockDb.query(
            'activity_details',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
          )).thenAnswer((_) async => [makeActivityDetailMap(id: 100)]);

      when(() => mockSegmentService.getSegmentEffortsForActivity(100))
          .thenAnswer((_) async => []);

      final result = await service.getActivityDetail(100);
      expect(result, isNotNull);
      expect(result!.id, 100);
    });
  });

  group('saveActivityDetail', () {
    test('inserts detail into database', () async {
      // First get a DetailedActivity from test data
      when(() => mockDb.query(
            'activity_details',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
          )).thenAnswer((_) async => [makeActivityDetailMap(id: 100)]);

      when(() => mockSegmentService.getSegmentEffortsForActivity(100))
          .thenAnswer((_) async => []);

      final detail = await service.getActivityDetail(100);

      when(() => mockDb.insert(
            'activity_details',
            any(),
            conflictAlgorithm: any(named: 'conflictAlgorithm'),
          )).thenAnswer((_) async => 1);

      await service.saveActivityDetail(detail!);

      verify(() => mockDb.insert(
            'activity_details',
            any(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          )).called(1);
    });
  });

  group('getActivityPhotos', () {
    test('returns empty list when no photos', () async {
      when(() => mockDb.query(
            'activity_photos',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
          )).thenAnswer((_) async => []);

      final result = await service.getActivityPhotos(100);
      expect(result, isEmpty);
    });

    test('returns photos for activity', () async {
      when(() => mockDb.query(
            'activity_photos',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
          )).thenAnswer((_) async => [
            makeActivityPhotoMap(activityId: 100, photoId: '500'),
            makeActivityPhotoMap(
                id: 2, activityId: 100, photoId: '501', uniqueId: 'def-456'),
          ]);

      final result = await service.getActivityPhotos(100);
      expect(result, hasLength(2));
    });

    test('returns empty list on database error', () async {
      when(() => mockDb.query(
            'activity_photos',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
          )).thenThrow(Exception('database error'));

      final result = await service.getActivityPhotos(100);
      expect(result, isEmpty);
    });
  });

  group('deleteActivities', () {
    test('returns deleted count', () async {
      // TODO: Fix transaction mocking - currently fails with mocktail
      // when(() => mockDb.transaction(any())).thenAnswer((invocation) {
      //   final callback = invocation.positionalArguments[0];
      //   return callback(mockTxn);
      // });

      when(() => mockTxn.delete(
            'activities',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
          )).thenAnswer((_) async => 1);

      when(() => mockDb.transaction(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0] as Function;
        return callback(mockTxn) as Future;
      });

      final result = await service.deleteActivities([100, 101, 102]);
      expect(result, 3);
    }, skip: 'Transaction mocking issue with mocktail');

    test('returns zero for empty list', () async {
      final result = await service.deleteActivities([]);
      expect(result, 0);
    });
  });

  group('getStreams', () {
    test('returns null when no streams exist', () async {
      when(() => mockDb.query(
            'activity_streams',
            where: any(named: 'where'),
            whereArgs: any(named: 'whereArgs'),
          )).thenAnswer((_) async => []);

      final result = await service.getStreams(100);
      expect(result, isNull);
    });
  });
}
