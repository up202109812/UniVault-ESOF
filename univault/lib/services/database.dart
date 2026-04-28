import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';
import '../models/study_material.dart';
import '../models/material_type.dart';
import 'dart:io';

// ─── Web in-memory store ──────────────────────────────────────────────────────
// SQLite doesn't work on Flutter Web. When kIsWeb == true we use these simple
// maps so you can test the full upload flow in the browser without any native
// plugin setup.

class _MemDb {
  static final Map<String, Map<String, dynamic>> students  = {
    'student_joao': {
      'id': 'student_joao',
      'name': 'João Silva',
      'email': 'joao.silva@up.pt',
      'creditBalance': 10,
      'degreeId': 'deg_leic',
    },
  };
  static final Map<String, Map<String, dynamic>> courses   = {
    'course_prog': {'id': 'course_prog', 'name': 'Programação',               'courseCode': 'PROG'},
    'course_md':   {'id': 'course_md',   'name': 'Matemática Discreta',        'courseCode': 'MD'},
    'course_am1':  {'id': 'course_am1',  'name': 'Análise Matemática I',       'courseCode': 'AM1'},
    'course_eda':  {'id': 'course_eda',  'name': 'Estruturas de Dados e Algoritmos', 'courseCode': 'EDA'},
    'course_bd':   {'id': 'course_bd',   'name': 'Bases de Dados',             'courseCode': 'BD'},
  };
  static final Map<String, Map<String, dynamic>> materials = {
    'mat_prog_1': {
      'id': 'mat_prog_1',
      'title': 'Resumo Programação (C)',
      'description': 'Apontamentos completos de C',
      'fileURL': '',
      'type': MaterialType.pdf.index,
      'unlockCost': 5,
      'likeCount': 3,
      'authorId': 'student_joao',
      'courseId': 'course_prog',
    },
  };
  static final Map<String, Map<String, dynamic>> transactions = {};
}
// ─────────────────────────────────────────────────────────────────────────────

class DatabaseService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'univault.db');

    final dbExists = await File(path).exists();
    if (dbExists) {
      try {
        final tempDb = await openDatabase(path);
        final result = await tempDb.rawQuery(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='materials'");
        await tempDb.close();
        if (result.isEmpty) {
          await File(path).delete();
        }
      } catch (e) {
        await File(path).delete();
      }
    }

    return openDatabase(path, version: 2, onCreate: _onCreate);
  }

  static Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
    await _insertTestData(db);
  }

  static Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE degrees (
        id TEXT PRIMARY KEY, name TEXT NOT NULL, degreeCode TEXT NOT NULL)
    ''');
    await db.execute('''
      CREATE TABLE students (
        id TEXT PRIMARY KEY, name TEXT NOT NULL, email TEXT NOT NULL,
        creditBalance INTEGER DEFAULT 5, degreeId TEXT)
    ''');
    await db.execute('''
      CREATE TABLE courses (
        id TEXT PRIMARY KEY, name TEXT NOT NULL, courseCode TEXT NOT NULL,
        academicYear TEXT NOT NULL, semester TEXT NOT NULL, degreeId TEXT NOT NULL)
    ''');
    await db.execute('''
      CREATE TABLE materials (
        id TEXT PRIMARY KEY, title TEXT NOT NULL, description TEXT NOT NULL,
        fileURL TEXT NOT NULL, type INTEGER NOT NULL, unlockCost INTEGER DEFAULT 5,
        likeCount INTEGER DEFAULT 0, authorId TEXT NOT NULL, courseId TEXT NOT NULL)
    ''');
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY, type INTEGER NOT NULL, amount INTEGER NOT NULL,
        studentId TEXT NOT NULL, materialId TEXT, timestamp TEXT NOT NULL)
    ''');
  }

  static Future<void> _insertTestData(Database db) async {
    await db.insert('degrees', {'id': 'deg_leic', 'name': 'Eng. Informática e Computação', 'degreeCode': 'L.EIC'});
    await db.insert('degrees', {'id': 'deg_lem',  'name': 'Eng. Mecânica',                 'degreeCode': 'L.EM'});

    for (final c in [
      {'id': 'course_prog', 'name': 'Programação',                    'courseCode': 'PROG', 'academicYear': '2024/2025', 'semester': '1', 'degreeId': 'deg_leic'},
      {'id': 'course_md',   'name': 'Matemática Discreta',             'courseCode': 'MD',   'academicYear': '2024/2025', 'semester': '2', 'degreeId': 'deg_leic'},
      {'id': 'course_am1',  'name': 'Análise Matemática I',            'courseCode': 'AM1',  'academicYear': '2024/2025', 'semester': '1', 'degreeId': 'deg_leic'},
      {'id': 'course_eda',  'name': 'Algoritmos e Estruturas de Dados','courseCode': 'AED',  'academicYear': '2024/2025', 'semester': '1', 'degreeId': 'deg_leic'},
      {'id': 'course_bd',   'name': 'Bases de Dados',                  'courseCode': 'BD',   'academicYear': '2024/2025', 'semester': '2', 'degreeId': 'deg_leic'},
    ]) {
      await db.insert('courses', c);
    }

    await db.insert('students', {
      'id': 'student_joao', 'name': 'João Silva',
      'email': 'joao.silva@up.pt', 'creditBalance': 10, 'degreeId': 'deg_leic',
    });

    await db.insert('materials', {
      'id': 'mat_prog_1', 'title': 'Resumo Programação (C)',
      'description': 'Apontamentos completos de C', 'fileURL': '',
      'type': MaterialType.pdf.index, 'unlockCost': 5, 'likeCount': 3,
      'authorId': 'student_joao', 'courseId': 'course_prog',
    });
  }

  // ─── Public API ─────────────────────────────────────────────────────────────

  static Future<List<StudyMaterial>> getAllMaterials() async {
    if (kIsWeb) {
      return _MemDb.materials.values.map(_matFromMap).toList();
    }
    final db = await database;
    return (await db.query('materials')).map(_matFromMap).toList();
  }

  static Future<String> findOrCreateCourse(
      String name, {
        String? code,
        String? degreeId,
        int? year,
        int? semester,
      }) async {
    final normName = name.toLowerCase();

    if (kIsWeb) {
      final existing = _MemDb.courses.values.firstWhere(
            (c) => (c['name'] as String).toLowerCase() == normName,
        orElse: () => {},
      );
      if (existing.isNotEmpty) return existing['id'] as String;

      final newId = 'course_${DateTime.now().millisecondsSinceEpoch}';
      _MemDb.courses[newId] = {
        'id': newId, 'name': name,
        'courseCode': code ?? name.substring(0, name.length.clamp(0, 6)).toUpperCase(),
      };
      return newId;
    }

    final db = await database;
    final existing = await db.query('courses',
        where: 'LOWER(name) = ?', whereArgs: [normName], limit: 1);
    if (existing.isNotEmpty) return existing.first['id'] as String;

    final newId = 'course_${DateTime.now().millisecondsSinceEpoch}';
    await db.insert('courses', {
      'id': newId,
      'name': name,
      'courseCode': code ?? name.substring(0, name.length.clamp(0, 6)).toUpperCase(),
      'academicYear': '2024/2025',
      'semester': semester?.toString() ?? '1',
      'degreeId': degreeId ?? 'deg_leic',
    });
    return newId;
  }

  static Future<String> saveUploadedFile(File file, String fileName) async {
    if (kIsWeb) return ''; // no filesystem on web
    final appDir = await getDatabasesPath();
    final dest = join(appDir, 'uploads', fileName);
    await Directory(join(appDir, 'uploads')).create(recursive: true);
    await file.copy(dest);
    return dest;
  }

  static Future<void> insertMaterial(StudyMaterial material) async {
    if (kIsWeb) {
      _MemDb.materials[material.id] = material.toMap();
      return;
    }
    final db = await database;
    await db.insert('materials', material.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> addCredits(String studentId, int amount) async {
    if (kIsWeb) {
      final s = _MemDb.students[studentId];
      if (s != null) s['creditBalance'] = (s['creditBalance'] as int) + amount;
      return;
    }
    final db = await database;
    await db.rawUpdate(
        'UPDATE students SET creditBalance = creditBalance + ? WHERE id = ?',
        [amount, studentId]);
  }

  static Future<int> getStudentCredits(String studentId) async {
    if (kIsWeb) {
      return (_MemDb.students[studentId]?['creditBalance'] as int?) ?? 0;
    }
    final db = await database;
    final result = await db.query('students',
        columns: ['creditBalance'],
        where: 'id = ?',
        whereArgs: [studentId],
        limit: 1);
    if (result.isEmpty) return 0;
    return result.first['creditBalance'] as int;
  }

  static Future<List<StudyMaterial>> getUnlockedMaterials(String studentId) async {
    if (kIsWeb) {
      final unlockedIds = _MemDb.transactions.values
          .where((t) => t['studentId'] == studentId && t['type'] == 1 && t['materialId'] != null)
          .map((t) => t['materialId'] as String)
          .toSet();
      return _MemDb.materials.values
          .where((m) => unlockedIds.contains(m['id']))
          .map(_matFromMap)
          .toList();
    }
    final db = await database;
    final txRows = await db.query('transactions',
        where: 'studentId = ? AND type = ? AND materialId IS NOT NULL',
        whereArgs: [studentId, 1]);
    if (txRows.isEmpty) return [];
    final ids = txRows.map((r) => r['materialId'] as String).toSet().toList();
    final placeholders = List.filled(ids.length, '?').join(',');
    final rows = await db.rawQuery(
        'SELECT * FROM materials WHERE id IN ($placeholders)', ids);
    return rows.map(_matFromMap).toList();
  }

  static Future<List<StudyMaterial>> getMaterialsByAuthor(String studentId) async {
    if (kIsWeb) {
      return _MemDb.materials.values
          .where((m) => m['authorId'] == studentId)
          .map(_matFromMap)
          .toList();
    }
    final db = await database;
    final rows = await db.query('materials',
        where: 'authorId = ?', whereArgs: [studentId]);
    return rows.map(_matFromMap).toList();
  }

  static Future<void> recordUnlock(
      String studentId, String materialId, int cost) async {
    if (kIsWeb) {
      final s = _MemDb.students[studentId];
      if (s != null) s['creditBalance'] = (s['creditBalance'] as int) - cost;
      final txId = 'tx_${DateTime.now().millisecondsSinceEpoch}';
      _MemDb.transactions[txId] = {
        'id': txId, 'type': 1, 'amount': cost,
        'studentId': studentId, 'materialId': materialId,
        'timestamp': DateTime.now().toIso8601String(),
      };
      return;
    }
    final db = await database;
    await db.rawUpdate(
        'UPDATE students SET creditBalance = creditBalance - ? WHERE id = ?',
        [cost, studentId]);
    await db.insert('transactions', {
      'id': 'tx_${DateTime.now().millisecondsSinceEpoch}',
      'type': 1, 'amount': cost,
      'studentId': studentId, 'materialId': materialId,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  static Future<void> deleteMaterial(String materialId) async {
    if (kIsWeb) {
      _MemDb.materials.remove(materialId);

      _MemDb.transactions.removeWhere(
            (key, value) => value['materialId'] == materialId,
      );
      return;
    }

    final db = await database;

    await db.delete(
      'transactions',
      where: 'materialId = ?',
      whereArgs: [materialId],
    );

    await db.delete(
      'materials',
      where: 'id = ?',
      whereArgs: [materialId],
    );
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  static StudyMaterial _matFromMap(Map<String, dynamic> map) => StudyMaterial(
    id:          map['id'] as String,
    title:       map['title'] as String,
    description: map['description'] as String,
    fileURL:     map['fileURL'] as String,
    type:        MaterialType.values[map['type'] as int],
    unlockCost:  map['unlockCost'] as int,
    likeCount:   map['likeCount'] as int,
    authorId:    map['authorId'] as String,
    courseId:    map['courseId'] as String,
  );
}