import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/analysis_record.dart';
import '../models/health_profile.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initializeDatabase();
    return _database!;
  }

  Future<Database> _initializeDatabase() async {
    final String databasePath = await getDatabasesPath();

    final String fullPath = join(databasePath, 'agap.db');
    return openDatabase(
      fullPath,
      version: 2,
      onCreate: _createDatabase,
      onUpgrade: _upgradeDatabase,
    );
  }

  Future<void> _createDatabase(Database database, int version) async {
    await _createAnalysisRecordsTable(database);
    await _createHealthProfilesTable(database);
  }

  Future<void> _upgradeDatabase(
    Database database,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createHealthProfilesTable(database);
    }
  }

  Future<void> _createAnalysisRecordsTable(Database database) async {
    await database.execute('''
    CREATE TABLE analysis_records(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      image_path TEXT NOT NULL,
      analysis_result TEXT NOT NULL,
      analysis_date TEXT NOT NULL
    )
    ''');
  }

  Future<void> _createHealthProfilesTable(Database database) async {
    await database.execute(''' 
  CREATE TABLE health_profiles(
  id INTEGER PRIMARY KEY,
  has_gluten_intolerance INTEGER NOT NULL DEFAULT 0,
  has_celiac_disease INTEGER NOT NULL DEFAULT 0,
  has_lactose_intolerance INTEGER NOT NULL DEFAULT 0,
  has_egg_allergy  INTEGER NOT NULL DEFAULT 0,
  has_soy_allergy  INTEGER NOT NULL DEFAULT 0,
  has_peanut_allergy  INTEGER NOT NULL DEFAULT 0,
  has_nut_allergy  INTEGER NOT NULL DEFAULT 0,
  is_vegan  INTEGER NOT NULL DEFAULT 0,
  is_vegetarian  INTEGER NOT NULL DEFAULT 0 )''');
  }

  Future<int> insertAnalysis(AnalysisRecord analysis) async {
    final Database db = await database;
    return db.insert('analysis_records', analysis.toMap());
  }

  Future<List<AnalysisRecord>> getAllAnalyses() async {
    final Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'analysis_records',
      orderBy: 'analysis_date DESC',
    );
    return maps.map((map) {
      return AnalysisRecord.fromMap(map);
    }).toList();
  }

  Future<int> saveHealthProfile(HealthProfile profile) async {
    final Database db = await database;

    return db.insert(
      'health_profiles',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<HealthProfile?> getHealthProfile() async {
    final Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'health_profiles',
      where: 'id= ?',
      whereArgs: [1],
      limit: 1,
    );

    if (maps.isEmpty) {
      return null;
    }

    return HealthProfile.fromMap(maps.first);
  }
}
