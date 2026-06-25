import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';
import '../models/diary_entry.dart';
import '../models/health_record.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();
  
  static Database? _database;
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'campus_saludable.db');
    return await openDatabase(
      path,
      version: 2, // Cambiamos la versión para forzar actualización
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
  }
  
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Si la tabla no tiene password, la recreamos
      await db.execute('DROP TABLE IF EXISTS students');
      await db.execute('DROP TABLE IF EXISTS diary_entries');
      await db.execute('DROP TABLE IF EXISTS health_records');
      await _createTables(db);
    }
  }
  
  Future<void> _createTables(Database db) async {
    // Tabla de estudiantes con password
    await db.execute('''
      CREATE TABLE students(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        career TEXT NOT NULL,
        studyHours INTEGER DEFAULT 0,
        achievements INTEGER DEFAULT 0,
        coins INTEGER DEFAULT 0,
        theme TEXT DEFAULT 'light'
      )
    ''');
    
    // Tabla de entradas del diario
    await db.execute('''
      CREATE TABLE diary_entries(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        content TEXT NOT NULL,
        imagePath TEXT,
        studentId INTEGER NOT NULL,
        FOREIGN KEY (studentId) REFERENCES students (id) ON DELETE CASCADE
      )
    ''');
    
    // Tabla de registros de salud
    await db.execute('''
      CREATE TABLE health_records(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        sleepHours REAL NOT NULL,
        eatingHabits TEXT NOT NULL,
        mood TEXT NOT NULL,
        exercise TEXT NOT NULL,
        studentId INTEGER NOT NULL,
        FOREIGN KEY (studentId) REFERENCES students (id) ON DELETE CASCADE
      )
    ''');
  }
  
  // ==================== ESTUDIANTES ====================
  
  Future<int> insertStudent(Student student) async {
    final db = await database;
    return await db.insert('students', student.toMap());
  }
  
  Future<Student?> getStudent(int id) async {
    final db = await database;
    final maps = await db.query(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Student.fromMap(maps.first);
    }
    return null;
  }
  
  Future<Student?> getStudentByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'students',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (maps.isNotEmpty) {
      return Student.fromMap(maps.first);
    }
    return null;
  }
  
  Future<int> updateStudent(Student student) async {
    final db = await database;
    return await db.update(
      'students',
      student.toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }
  
  // ==================== DIARIO ====================
  
  Future<int> insertDiaryEntry(DiaryEntry entry) async {
    final db = await database;
    return await db.insert('diary_entries', entry.toMap());
  }
  
  Future<List<DiaryEntry>> getDiaryEntries(int studentId) async {
    final db = await database;
    final maps = await db.query(
      'diary_entries',
      where: 'studentId = ?',
      whereArgs: [studentId],
      orderBy: 'date DESC, time DESC',
    );
    return maps.map((map) => DiaryEntry.fromMap(map)).toList();
  }
  
  Future<int> deleteDiaryEntry(int id) async {
    final db = await database;
    return await db.delete(
      'diary_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  // ==================== SALUD ====================
  
  Future<int> insertHealthRecord(HealthRecord record) async {
    final db = await database;
    return await db.insert('health_records', record.toMap());
  }
  
  Future<List<HealthRecord>> getHealthRecords(int studentId) async {
    final db = await database;
    final maps = await db.query(
      'health_records',
      where: 'studentId = ?',
      whereArgs: [studentId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => HealthRecord.fromMap(map)).toList();
  }
  
  Future<List<HealthRecord>> getHealthRecordsByWeek(int studentId) async {
    final db = await database;
    final maps = await db.query(
      'health_records',
      where: 'studentId = ?',
      whereArgs: [studentId],
      orderBy: 'date DESC',
      limit: 7,
    );
    return maps.reversed.map((map) => HealthRecord.fromMap(map)).toList();
  }
}
