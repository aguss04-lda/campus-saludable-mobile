import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';
import '../models/diary_entry.dart';
import '../models/health_record.dart';
import '../models/study_session.dart';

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
      version: 3, // Cambiamos a versión 3 para forzar actualización
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
  }
  
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    print('Actualizando base de datos de versión $oldVersion a $newVersion');
    // Si la tabla no existe, la creamos
    await db.execute('''
      CREATE TABLE IF NOT EXISTS study_sessions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        subject TEXT NOT NULL,
        duration INTEGER NOT NULL,
        date TEXT NOT NULL,
        completed INTEGER DEFAULT 0,
        coins_earned INTEGER,
        FOREIGN KEY (user_id) REFERENCES students (id) ON DELETE CASCADE
      )
    ''');
  }
  
  Future<void> _createTables(Database db) async {
    // Tabla de estudiantes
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
    
    // Tabla de sesiones de estudio
    await db.execute('''
      CREATE TABLE study_sessions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        subject TEXT NOT NULL,
        duration INTEGER NOT NULL,
        date TEXT NOT NULL,
        completed INTEGER DEFAULT 0,
        coins_earned INTEGER,
        FOREIGN KEY (user_id) REFERENCES students (id) ON DELETE CASCADE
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
  
  // ==================== ESTUDIO ====================
  
  Future<int> insertStudySession(StudySession session) async {
    final db = await database;
    return await db.insert('study_sessions', session.toMap());
  }
  
  Future<List<StudySession>> getStudySessions(int studentId) async {
    final db = await database;
    final maps = await db.query(
      'study_sessions',
      where: 'user_id = ?',
      whereArgs: [studentId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => StudySession.fromMap(map)).toList();
  }
  
  Future<int> getTotalStudyMinutes(int studentId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(duration) as total FROM study_sessions WHERE user_id = ? AND completed = 1',
      [studentId],
    );
    return result.first['total'] as int? ?? 0;
  }
  
  Future<int> getTodayStudyMinutes(int studentId) async {
    final db = await database;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final result = await db.rawQuery(
      'SELECT SUM(duration) as total FROM study_sessions WHERE user_id = ? AND date LIKE ? AND completed = 1',
      [studentId, '$today%'],
    );
    return result.first['total'] as int? ?? 0;
  }
}
