import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:zwiftdataviewer/utils/database/database_helper.dart';
import 'package:zwiftdataviewer/utils/database/services/segment_effort_service.dart';

class MockDatabaseHelper extends Mock implements DatabaseHelper {}

class MockDatabase extends Mock implements Database {}

class MockBatch extends Mock implements Batch {}

class MockTransaction extends Mock implements Transaction {}

class MockSegmentEffortService extends Mock implements SegmentEffortService {}
