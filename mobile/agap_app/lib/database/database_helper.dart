import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/analysis_record.dart';

class DatabaseHelper{
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance=DatabaseHelper._privateConstructor();
  
  static Database?_database;
  Future<Database> get database async{
    if(_database != null){
      return _database!;
    }
    _database=await _initializeDatabase();
    return _database!;
  }

 Future<Database>_initializeDatabase() async{
  final String databasePath=await getDatabasesPath();
  
  final String fullPath=join(
    databasePath,
    'agap.db',
  );
  return openDatabase(
    fullPath,
    version: 1,
    onCreate: _createDatabase,
  );
 }

 Future<void>_createDatabase(
  Database database,
  int version,
 ) async{
  await database.execute(
  '''
    CREATE TABLE analysis_records(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      image_path TEXT NOT NULL,
      analysis_result TEXT NOT NULL,
      analysis_date TEXT NOT NULL
    )
    ''',
  );
 }

 Future<int> insertAnalysis(AnalysisRecord analysis) async{
  final Database db=await database;
  return await db.insert(
    'analysis_records',
    analysis.toMap(),
  );
 }

 Future<List<AnalysisRecord>> getAllAnalyses() async{
  final Database db= await database;
  final List<Map<String,dynamic>>maps=await db.query(
    'analysis_records',
    orderBy: 'analysis_date DESC',
  );
  return maps.map((map){
    return AnalysisRecord.fromMap(map);
  }).toList();
 }
}