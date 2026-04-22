import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';
import '../models/material.dart';
import '../models/material_type.dart';
import 'dart:io';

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
            "SELECT name FROM sqlite_master WHERE type='table' AND name='materials'"
        );
        await tempDb.close();

        if (result.isEmpty) {
          await File(path).delete();
          print("Base de dados antiga removida (sem tabela materials).");
        }
      } catch (e) {
        await File(path).delete();
        print("Erro ao verificar base de dados, removendo: $e");
      }
    }

    return openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await _createTables(db);
    await _insertTestData(db);
  }

  static Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE students (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        creditBalance INTEGER DEFAULT 5
      )
    ''');

    await db.execute('''
      CREATE TABLE materials (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        fileURL TEXT NOT NULL,
        type INTEGER NOT NULL,
        unlockCost INTEGER DEFAULT 5,
        likeCount INTEGER DEFAULT 0,
        authorId TEXT NOT NULL,
        courseId TEXT NOT NULL,
        FOREIGN KEY (authorId) REFERENCES students(id),
        FOREIGN KEY (courseId) REFERENCES courses(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE courses (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        courseCode TEXT NOT NULL,
        academicYear TEXT NOT NULL,
        semester TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _insertTestData(Database db) async {
    // Cursos
    await db.insert('courses', {
      'id': 'course_leic',
      'name': 'Engenharia Informática',
      'courseCode': 'LEIC',
      'academicYear': '2024/2025',
      'semester': '2º Semestre'
    });
    await db.insert('courses', {
      'id': 'course_legi',
      'name': 'Engenharia Industrial',
      'courseCode': 'LEGI',
      'academicYear': '2024/2025',
      'semester': '2º Semestre'
    });

    // Estudantes
    await db.insert('students', {
      'id': 'student_joao',
      'name': 'João Silva',
      'email': 'joao.silva@up.pt',
      'creditBalance': 10
    });
    await db.insert('students', {
      'id': 'student_maria',
      'name': 'Maria Santos',
      'email': 'maria.santos@up.pt',
      'creditBalance': 15
    });

    // Materiais
    await db.insert('materials', {
      'id': 'mat1',
      'title': 'Mecânica dos Fluídos - Resumo',
      'description': 'Resumo sobre mecânica dos fluídos com exemplos.',
      'fileURL': 'https://example.com/mecanica.pdf',
      'type': MaterialType.pdf.index,
      'unlockCost': 5,
      'likeCount': 2,
      'authorId': 'student_joao',
      'courseId': 'course_legi'
    });
    await db.insert('materials', {
      'id': 'mat2',
      'title': 'Análise Matemática - Exercícios',
      'description': 'Coletânea de exercícios resolvidos.',
      'fileURL': 'https://example.com/analise.pdf',
      'type': MaterialType.pdf.index,
      'unlockCost': 3,
      'likeCount': 5,
      'authorId': 'student_maria',
      'courseId': 'course_legi'
    });
  }

  static Future<List<StudyMaterial>> getAllMaterials() async {
    final db = await database;
    final maps = await db.query('materials');
    return maps.map((map) => StudyMaterial(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      fileURL: map['fileURL'] as String,
      type: MaterialType.values[map['type'] as int],
      unlockCost: map['unlockCost'] as int,
      likeCount: map['likeCount'] as int,
      authorId: map['authorId'] as String,
      courseId: map['courseId'] as String,
    )).toList();
  }
}