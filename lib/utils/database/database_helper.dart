import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;
  static const int _currentVersion = 8; // Added climb_analysis table

  // Singleton pattern
  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String path = join(await getDatabasesPath(), 'zwift_data.db');

    return await openDatabase(
      path,
      version: _currentVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create version tracking table
    await db.execute('''
      CREATE TABLE db_version (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        version INTEGER NOT NULL,
        last_updated TEXT NOT NULL,
        description TEXT
      )
    ''');

    // Insert initial version record
    await db.insert('db_version', {
      'id': 1,
      'version': version,
      'last_updated': DateTime.now().toIso8601String(),
      'description': 'Initial database creation'
    });

    // Create tables
    await db.execute('''
      CREATE TABLE activities (
        id INTEGER PRIMARY KEY,
        resource_state INTEGER,
        athlete_id INTEGER,
        name TEXT,
        distance REAL,
        moving_time INTEGER,
        elapsed_time INTEGER,
        total_elevation_gain REAL,
        type TEXT,
        sport_type TEXT,
        start_date TEXT,
        start_date_local TEXT,
        timezone TEXT,
        utc_offset REAL,
        location_city TEXT,
        location_state TEXT,
        location_country TEXT,
        achievement_count INTEGER,
        kudos_count INTEGER,
        comment_count INTEGER,
        athlete_count INTEGER,
        photo_count INTEGER,
        trainer INTEGER,
        commute INTEGER,
        manual INTEGER,
        private INTEGER,
        visibility TEXT,
        flagged INTEGER,
        gear_id TEXT,
        start_latlng TEXT,
        end_latlng TEXT,
        average_speed REAL,
        max_speed REAL,
        average_cadence REAL,
        average_watts REAL,
        max_watts INTEGER,
        weighted_average_watts INTEGER,
        kilojoules REAL,
        device_watts INTEGER,
        has_heartrate INTEGER,
        average_heartrate REAL,
        max_heartrate REAL,
        heartrate_opt_out INTEGER,
        display_hide_heartrate_option INTEGER,
        elev_high REAL,
        elev_low REAL,
        upload_id INTEGER,
        upload_id_str TEXT,
        external_id TEXT,
        from_accepted_tag INTEGER,
        pr_count INTEGER,
        total_photo_count INTEGER,
        has_kudoed INTEGER,
        json_data TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE activity_details (
        id INTEGER PRIMARY KEY,
        json_data TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE activity_photos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_id INTEGER,
        photo_id INTEGER,
        unique_id TEXT,
        json_data TEXT,
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE activity_streams (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_id INTEGER,
        json_data TEXT,
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE segment_efforts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_id INTEGER,
        segment_id INTEGER,
        segment_name TEXT,
        elapsed_time INTEGER,
        moving_time INTEGER,
        start_date TEXT,
        start_date_local TEXT,
        distance REAL,
        start_index INTEGER,
        end_index INTEGER,
        average_watts REAL,
        average_cadence REAL,
        average_heartrate REAL,
        max_heartrate REAL,
        pr_rank INTEGER,
        hidden INTEGER,
        elevation_difference REAL,
        average_grade REAL,
        climb_category INTEGER,
        json_data TEXT,
        FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE
      )
    ''');

    // Create world_calendar table
    await db.execute('''
      CREATE TABLE world_calendar (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        calendar_date TEXT NOT NULL,
        world_id INTEGER NOT NULL,
        world_name TEXT NOT NULL,
        world_url TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        UNIQUE(calendar_date, world_id)
      )
    ''');

    // Create climb_calendar table
    await db.execute('''
      CREATE TABLE climb_calendar (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        calendar_date TEXT NOT NULL,
        climb_id INTEGER NOT NULL,
        climb_name TEXT NOT NULL,
        climb_url TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        UNIQUE(calendar_date, climb_id)
      )
    ''');

    // Create user_route_interactions table
    await db.execute('''
      CREATE TABLE user_route_interactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        athlete_id TEXT NOT NULL,
        activity_id INTEGER NOT NULL,
        route_id INTEGER NOT NULL,
        route_name TEXT,
        world_name TEXT,
        distance_meters REAL,
        elevation_meters REAL,
        completed_at TEXT NOT NULL,
        average_power REAL,
        average_heartrate REAL,
        moving_time INTEGER,
        enjoyment_rating INTEGER,
        difficulty_rating INTEGER,
        notes TEXT,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        UNIQUE(activity_id, route_id)
      )
    ''');

    // Create route_recommendations table
    await db.execute('''
      CREATE TABLE route_recommendations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        athlete_id TEXT NOT NULL,
        route_id INTEGER NOT NULL,
        route_name TEXT,
        world_name TEXT,
        distance_meters REAL,
        elevation_meters REAL,
        recommendation_type TEXT NOT NULL,
        confidence_score REAL NOT NULL,
        reasoning TEXT,
        scoring_factors TEXT,
        generated_at TEXT NOT NULL,
        expires_at TEXT,
        is_viewed INTEGER DEFAULT 0,
        is_completed INTEGER DEFAULT 0,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        updated_at TEXT,
        UNIQUE(athlete_id, route_id, recommendation_type)
      )
    ''');

    // Create climb_analysis table
    await db.execute('''
      CREATE TABLE climb_analysis (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_id INTEGER NOT NULL UNIQUE,
        total_climbs INTEGER NOT NULL,
        total_elevation_gain REAL NOT NULL,
        analyzed_at TEXT NOT NULL,
        json_data TEXT NOT NULL,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Create indexes for faster queries
    await _createIndexes(db);
  }

  Future<void> _createIndexes(Database db) async {
    // Existing indexes
    await db.execute(
        'CREATE INDEX idx_activities_start_date ON activities(start_date)');
    await db.execute('CREATE INDEX idx_activities_type ON activities(type)');
    await db.execute(
        'CREATE INDEX idx_activities_sport_type ON activities(sport_type)');
    await db.execute(
        'CREATE INDEX idx_activity_photos_activity_id ON activity_photos(activity_id)');
    await db.execute(
        'CREATE INDEX idx_activity_streams_activity_id ON activity_streams(activity_id)');

    // Additional indexes for frequently queried fields
    await db.execute('CREATE INDEX idx_activities_name ON activities(name)');
    await db.execute(
        'CREATE INDEX idx_activities_distance ON activities(distance)');
    await db.execute(
        'CREATE INDEX idx_activities_moving_time ON activities(moving_time)');
    await db.execute(
        'CREATE INDEX idx_activities_total_elevation_gain ON activities(total_elevation_gain)');
    await db.execute(
        'CREATE INDEX idx_activities_average_watts ON activities(average_watts)');
    await db.execute(
        'CREATE INDEX idx_activities_weighted_average_watts ON activities(weighted_average_watts)');
    await db.execute(
        'CREATE INDEX idx_activities_has_heartrate ON activities(has_heartrate)');

    // Index for activity photos unique_id
    await db.execute(
        'CREATE INDEX idx_activity_photos_unique_id ON activity_photos(unique_id)');

    // Indexes for segment efforts
    await db.execute(
        'CREATE INDEX idx_segment_efforts_activity_id ON segment_efforts(activity_id)');
    await db.execute(
        'CREATE INDEX idx_segment_efforts_segment_id ON segment_efforts(segment_id)');
    await db.execute(
        'CREATE INDEX idx_segment_efforts_segment_name ON segment_efforts(segment_name)');
    await db.execute(
        'CREATE INDEX idx_segment_efforts_elapsed_time ON segment_efforts(elapsed_time)');
    await db.execute(
        'CREATE INDEX idx_segment_efforts_start_date ON segment_efforts(start_date)');

    // Indexes for user_route_interactions
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_user_route_interactions_athlete_id ON user_route_interactions(athlete_id)');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_user_route_interactions_route_id ON user_route_interactions(route_id)');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_user_route_interactions_completed_at ON user_route_interactions(completed_at)');

    // Indexes for route_recommendations
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_route_recommendations_athlete_id ON route_recommendations(athlete_id)');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_route_recommendations_route_id ON route_recommendations(route_id)');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_route_recommendations_expires_at ON route_recommendations(expires_at)');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_route_recommendations_confidence_score ON route_recommendations(confidence_score)');

    // Indexes for world_calendar
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_world_calendar_date ON world_calendar(calendar_date)');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_world_calendar_world_id ON world_calendar(world_id)');

    // Indexes for climb_calendar
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_climb_calendar_date ON climb_calendar(calendar_date)');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_climb_calendar_climb_id ON climb_calendar(climb_id)');

    // Indexes for climb_analysis
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_climb_analysis_activity_id ON climb_analysis(activity_id)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      // Handle database migrations here when schema changes
      if (kDebugMode) {
        print('Database upgrade from $oldVersion to $newVersion');
      }

      // Migration logic for version 2
      if (oldVersion < 2) {
        // Create version tracking table if it doesn't exist
        await db.execute('''
          CREATE TABLE IF NOT EXISTS db_version (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            version INTEGER NOT NULL,
            last_updated TEXT NOT NULL,
            description TEXT
          )
        ''');

        // Check if version record exists
        final List<Map<String, dynamic>> versionRecords =
            await db.query('db_version');
        if (versionRecords.isEmpty) {
          // Insert initial version record
          await db.insert('db_version', {
            'id': 1,
            'version': 2,
            'last_updated': DateTime.now().toIso8601String(),
            'description': 'Added version tracking and additional indexes'
          });
        } else {
          // Update version record
          await db.update(
              'db_version',
              {
                'version': 2,
                'last_updated': DateTime.now().toIso8601String(),
                'description': 'Added version tracking and additional indexes'
              },
              where: 'id = 1');
        }

        // Create additional indexes
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_activities_name ON activities(name)');
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_activities_distance ON activities(distance)');
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_activities_moving_time ON activities(moving_time)');
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_activities_total_elevation_gain ON activities(total_elevation_gain)');
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_activities_average_watts ON activities(average_watts)');
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_activities_weighted_average_watts ON activities(weighted_average_watts)');
        await db.execute(
            'CREATE INDEX IF NOT EXISTS idx_activities_has_heartrate ON activities(has_heartrate)');
      }

      if (oldVersion < 3) {
        // Migration to version 3 - Add unique_id column to activity_photos table
        try {
          // Check if the column already exists
          final List<Map<String, dynamic>> columns =
              await db.rawQuery('PRAGMA table_info(activity_photos)');
          bool uniqueIdExists = false;
          for (var column in columns) {
            if (column['name'] == 'unique_id') {
              uniqueIdExists = true;
              break;
            }
          }

          if (!uniqueIdExists) {
            // Add the unique_id column
            await db.execute(
                'ALTER TABLE activity_photos ADD COLUMN unique_id TEXT');
            if (kDebugMode) {
              print('Added unique_id column to activity_photos table');
            }

            // Create an index on the unique_id column
            await db.execute(
                'CREATE INDEX idx_activity_photos_unique_id ON activity_photos(unique_id)');
            if (kDebugMode) {
              print(
                  'Created index on unique_id column in activity_photos table');
            }
          } else {
            if (kDebugMode) {
              print('unique_id column already exists in activity_photos table');
            }

            // Check if the index exists
            final List<Map<String, dynamic>> indexes = await db.rawQuery(
                "SELECT name FROM sqlite_master WHERE type='index' AND name='idx_activity_photos_unique_id'");
            if (indexes.isEmpty) {
              // Create the index if it doesn't exist
              await db.execute(
                  'CREATE INDEX idx_activity_photos_unique_id ON activity_photos(unique_id)');
              if (kDebugMode) {
                print(
                    'Created index on unique_id column in activity_photos table');
              }
            } else {
              if (kDebugMode) {
                print(
                    'Index on unique_id column already exists in activity_photos table');
              }
            }
          }

          // Update version record
          await db.update(
              'db_version',
              {
                'version': 3,
                'last_updated': DateTime.now().toIso8601String(),
                'description': 'Added unique_id column to activity_photos table'
              },
              where: 'id = 1');

          if (kDebugMode) {
            print('Migration to version 3 completed successfully');
          }
        } catch (e) {
          if (kDebugMode) {
            print('Error during migration to version 3: $e');
          }
          // Continue with other migrations even if this one fails
        }
      }

      if (oldVersion < 4) {
        // Migration to version 4 - Add segment_efforts table
        try {
          // Create segment_efforts table
          await db.execute('''
            CREATE TABLE IF NOT EXISTS segment_efforts (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              activity_id INTEGER,
              segment_id INTEGER,
              segment_name TEXT,
              elapsed_time INTEGER,
              moving_time INTEGER,
              start_date TEXT,
              start_date_local TEXT,
              distance REAL,
              start_index INTEGER,
              end_index INTEGER,
              average_watts REAL,
              average_cadence REAL,
              average_heartrate REAL,
              max_heartrate REAL,
              pr_rank INTEGER,
              hidden INTEGER,
              elevation_difference REAL,
              average_grade REAL,
              climb_category INTEGER,
              json_data TEXT,
              FOREIGN KEY (activity_id) REFERENCES activities (id) ON DELETE CASCADE
            )
          ''');

          if (kDebugMode) {
            print('Created segment_efforts table');
          }

          // Create indexes for segment_efforts table
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_segment_efforts_activity_id ON segment_efforts(activity_id)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_segment_efforts_segment_id ON segment_efforts(segment_id)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_segment_efforts_segment_name ON segment_efforts(segment_name)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_segment_efforts_elapsed_time ON segment_efforts(elapsed_time)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_segment_efforts_start_date ON segment_efforts(start_date)');

          if (kDebugMode) {
            print('Created indexes for segment_efforts table');
          }

          // Update version record
          await db.update(
              'db_version',
              {
                'version': 4,
                'last_updated': DateTime.now().toIso8601String(),
                'description': 'Added segment_efforts table'
              },
              where: 'id = 1');

          if (kDebugMode) {
            print('Migration to version 4 completed successfully');
          }
        } catch (e) {
          if (kDebugMode) {
            print('Error during migration to version 4: $e');
          }
          // Continue with other migrations even if this one fails
        }
      }

      if (oldVersion < 5) {
        // Migration to version 5 - Add route recommendations tables
        try {
          // Create user_route_interactions table
          await db.execute('''
            CREATE TABLE IF NOT EXISTS user_route_interactions (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              route_id INTEGER NOT NULL,
              activity_id INTEGER NOT NULL,
              athlete_id TEXT NOT NULL,
              completed_at TEXT NOT NULL,
              completion_time_seconds REAL,
              average_power REAL,
              average_heart_rate REAL,
              max_power REAL,
              max_heart_rate REAL,
              normalized_power REAL,
              intensity_factor REAL,
              training_stress_score REAL,
              average_speed REAL,
              max_speed REAL,
              elevation_gain REAL,
              perceived_effort TEXT,
              enjoyment_rating REAL,
              was_personal_record INTEGER DEFAULT 0,
              additional_metrics TEXT,
              created_at TEXT DEFAULT CURRENT_TIMESTAMP,
              updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
              UNIQUE(activity_id, route_id)
            )
          ''');

          // Create route_recommendations table
          await db.execute('''
            CREATE TABLE IF NOT EXISTS route_recommendations (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              athlete_id TEXT NOT NULL,
              route_id INTEGER NOT NULL,
              confidence_score REAL NOT NULL,
              recommendation_type TEXT NOT NULL,
              reasoning TEXT NOT NULL,
              scoring_factors TEXT NOT NULL,
              generated_at TEXT NOT NULL,
              is_viewed INTEGER DEFAULT 0,
              is_completed INTEGER DEFAULT 0,
              expires_at TEXT,
              created_at TEXT DEFAULT CURRENT_TIMESTAMP,
              updated_at TEXT DEFAULT CURRENT_TIMESTAMP,
              UNIQUE(athlete_id, route_id, recommendation_type)
            )
          ''');

          // Create indexes for performance
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_user_route_interactions_athlete_id ON user_route_interactions(athlete_id)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_user_route_interactions_route_id ON user_route_interactions(route_id)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_user_route_interactions_completed_at ON user_route_interactions(completed_at)');

          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_route_recommendations_athlete_id ON route_recommendations(athlete_id)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_route_recommendations_route_id ON route_recommendations(route_id)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_route_recommendations_confidence_score ON route_recommendations(confidence_score)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_route_recommendations_generated_at ON route_recommendations(generated_at)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_route_recommendations_expires_at ON route_recommendations(expires_at)');

          if (kDebugMode) {
            print('Created route recommendations tables and indexes');
          }

          // Update version record
          await db.update(
              'db_version',
              {
                'version': 5,
                'last_updated': DateTime.now().toIso8601String(),
                'description':
                    'Added route recommendations and user route interactions tables'
              },
              where: 'id = 1');

          if (kDebugMode) {
            print('Migration to version 5 completed successfully');
          }
        } catch (e) {
          if (kDebugMode) {
            print('Error during migration to version 5: $e');
          }
          // Continue with other migrations even if this one fails
        }
      }

      if (oldVersion < 6) {
        // Migration to version 6 - Add world calendar and climb calendar tables
        try {
          // Create world_calendar table
          await db.execute('''
            CREATE TABLE IF NOT EXISTS world_calendar (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              calendar_date TEXT NOT NULL,
              world_id INTEGER NOT NULL,
              world_name TEXT NOT NULL,
              world_url TEXT,
              created_at TEXT DEFAULT CURRENT_TIMESTAMP,
              UNIQUE(calendar_date, world_id)
            )
          ''');

          // Create climb_calendar table
          await db.execute('''
            CREATE TABLE IF NOT EXISTS climb_calendar (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              calendar_date TEXT NOT NULL,
              climb_id INTEGER NOT NULL,
              climb_name TEXT NOT NULL,
              climb_url TEXT,
              created_at TEXT DEFAULT CURRENT_TIMESTAMP,
              UNIQUE(calendar_date, climb_id)
            )
          ''');

          // Create indexes for performance
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_world_calendar_date ON world_calendar(calendar_date)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_world_calendar_world_id ON world_calendar(world_id)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_climb_calendar_date ON climb_calendar(calendar_date)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_climb_calendar_climb_id ON climb_calendar(climb_id)');

          if (kDebugMode) {
            debugPrint(
                'Created world_calendar and climb_calendar tables and indexes');
          }

          // Update version record
          await db.update(
              'db_version',
              {
                'version': 6,
                'last_updated': DateTime.now().toIso8601String(),
                'description': 'Added world_calendar and climb_calendar tables'
              },
              where: 'id = 1');

          if (kDebugMode) {
            debugPrint('Migration to version 6 completed successfully');
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('Error during migration to version 6: $e');
          }
          // Continue even if this migration fails
        }
      }

      if (oldVersion < 7) {
        // Migration to version 7 - Ensure calendar tables exist (retry for failed v6 upgrades)
        try {
          if (kDebugMode) {
            debugPrint(
                'Running migration to version 7 (ensuring calendar tables exist)...');
          }

          // Ensure world_calendar table exists
          await db.execute('''
            CREATE TABLE IF NOT EXISTS world_calendar (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              calendar_date TEXT NOT NULL,
              world_id INTEGER NOT NULL,
              world_name TEXT NOT NULL,
              world_url TEXT,
              created_at TEXT DEFAULT CURRENT_TIMESTAMP,
              UNIQUE(calendar_date, world_id)
            )
          ''');

          // Ensure climb_calendar table exists
          await db.execute('''
            CREATE TABLE IF NOT EXISTS climb_calendar (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              calendar_date TEXT NOT NULL,
              climb_id INTEGER NOT NULL,
              climb_name TEXT NOT NULL,
              climb_url TEXT,
              created_at TEXT DEFAULT CURRENT_TIMESTAMP,
              UNIQUE(calendar_date, climb_id)
            )
          ''');

          // Ensure indexes exist
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_world_calendar_date ON world_calendar(calendar_date)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_world_calendar_world_id ON world_calendar(world_id)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_climb_calendar_date ON climb_calendar(calendar_date)');
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_climb_calendar_climb_id ON climb_calendar(climb_id)');

          if (kDebugMode) {
            debugPrint('✅ Calendar tables and indexes verified/created');
          }

          // Update version record
          await db.update(
              'db_version',
              {
                'version': 7,
                'last_updated': DateTime.now().toIso8601String(),
                'description':
                    'Ensured world_calendar and climb_calendar tables exist'
              },
              where: 'id = 1');

          if (kDebugMode) {
            debugPrint('Migration to version 7 completed successfully');
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('❌ Error during migration to version 7: $e');
          }
          // Rethrow critical database errors
          rethrow;
        }
      }

      if (oldVersion < 8) {
        // Migration to version 8 - Add climb_analysis table
        try {
          if (kDebugMode) {
            debugPrint(
                'Running migration to version 8 (adding climb_analysis table)...');
          }

          // Create climb_analysis table
          await db.execute('''
            CREATE TABLE IF NOT EXISTS climb_analysis (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              activity_id INTEGER NOT NULL UNIQUE,
              total_climbs INTEGER NOT NULL,
              total_elevation_gain REAL NOT NULL,
              analyzed_at TEXT NOT NULL,
              json_data TEXT NOT NULL,
              created_at TEXT DEFAULT CURRENT_TIMESTAMP
            )
          ''');

          // Create index for faster lookups
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_climb_analysis_activity_id ON climb_analysis(activity_id)');

          if (kDebugMode) {
            debugPrint('✅ Climb analysis table and index created');
          }

          // Update version record
          await db.update(
              'db_version',
              {
                'version': 8,
                'last_updated': DateTime.now().toIso8601String(),
                'description':
                    'Added climb_analysis table for activity climb detection'
              },
              where: 'id = 1');

          if (kDebugMode) {
            debugPrint('Migration to version 8 completed successfully');
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('❌ Error during migration to version 8: $e');
          }
          // Rethrow critical database errors
          rethrow;
        }
      }
    }
  }

  // Method to check and perform migrations
  Future<void> checkAndMigrate() async {
    final db = await database;
    final version = await db.getVersion();
    if (version < _currentVersion) {
      await _onUpgrade(db, version, _currentVersion);
      await db.setVersion(_currentVersion);

      // Update version record
      try {
        await db.update(
            'db_version',
            {
              'version': _currentVersion,
              'last_updated': DateTime.now().toIso8601String(),
            },
            where: 'id = 1');
      } catch (e) {
        // Table might not exist in very old versions
        if (kDebugMode) {
          print('Error updating version record: $e');
        }
      }
    }
  }

  // Get database version history
  Future<Map<String, dynamic>> getVersionInfo() async {
    final db = await database;
    try {
      final List<Map<String, dynamic>> versionRecords =
          await db.query('db_version');
      if (versionRecords.isNotEmpty) {
        return versionRecords.first;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error getting version info: $e');
      }
    }
    return {
      'version': await db.getVersion(),
      'last_updated': 'Unknown',
      'description': 'Version record not found'
    };
  }

  // Log a migration event
  Future<void> logMigration(int version, String description) async {
    final db = await database;
    try {
      await db.update(
          'db_version',
          {
            'version': version,
            'last_updated': DateTime.now().toIso8601String(),
            'description': description
          },
          where: 'id = 1');
    } catch (e) {
      if (kDebugMode) {
        print('Error logging migration: $e');
      }
    }
  }

  // Helper method to close the database
  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }

  // Helper method to check if the database file exists
  Future<bool> databaseFileExists() async {
    final String path = join(await getDatabasesPath(), 'zwift_data.db');
    final file = File(path);
    final exists = await file.exists();
    if (kDebugMode) {
      print('Database file path: $path');
      print('Database file exists: $exists');
    }
    return exists;
  }

  // Helper method to get database file size
  Future<int> getDatabaseFileSize() async {
    final String path = join(await getDatabasesPath(), 'zwift_data.db');
    final file = File(path);
    if (await file.exists()) {
      final size = await file.length();
      if (kDebugMode) {
        print('Database file size: $size bytes');
      }
      return size;
    }
    return 0;
  }

  // Helper method to reset the activity photos table
  Future<void> resetActivityPhotosTable() async {
    final db = await database;

    try {
      await db.transaction((txn) async {
        // Delete all records from the activity_photos table
        final count = await txn.delete('activity_photos');

        if (kDebugMode) {
          print('Deleted $count records from activity_photos table');
        }

        // Reset the SQLite sequence for the table
        await txn.execute(
            'DELETE FROM sqlite_sequence WHERE name = ?', ['activity_photos']);

        if (kDebugMode) {
          print('Reset sequence for activity_photos table');
        }
      });

      if (kDebugMode) {
        print('Activity photos table reset successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error resetting activity photos table: $e');
      }
      rethrow;
    }
  }

  // Helper method to get table row counts
  Future<Map<String, int>> getTableRowCounts() async {
    final db = await database;
    final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name NOT IN ('android_metadata', 'sqlite_sequence')");

    final Map<String, int> counts = {};
    for (var table in tables) {
      final tableName = table['name'] as String;
      final count = Sqflite.firstIntValue(
              await db.rawQuery('SELECT COUNT(*) FROM $tableName')) ??
          0;
      counts[tableName] = count;
    }

    return counts;
  }
}
