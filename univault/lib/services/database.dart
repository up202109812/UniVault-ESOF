import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';
import '../models/material.dart';
import '../models/material_type.dart';

class DatabaseService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'univault.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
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
    await db.insert('materials', {
      'id': 'mat3',
      'title': 'Programação em Dart',
      'description': 'Slides sobre programação orientada a objetos.',
      'fileURL': 'https://example.com/dart.pptx',
      'type': MaterialType.slides.index,
      'unlockCost': 4,
      'likeCount': 1,
      'authorId': 'student_joao',
      'courseId': 'course_leic'
    });
  }

  static Future<Student?> getStudentById(String id) async {
    final db = await database;
    final maps = await db.query('students', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    final map = maps.first;
    return Student(
      id: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      creditBalance: map['creditBalance'] as int,
    );
  }

  static Future<void> updateCreditBalance(String studentId, int newBalance) async {
    final db = await database;
    await db.update(
      'students',
      {'creditBalance': newBalance},
      where: 'id = ?',
      whereArgs: [studentId],
    );
  }

  static Future<List<Material>> getAllMaterials() async {
    final db = await database;
    final maps = await db.query('materials');
    return maps.map((map) => Material(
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

  static Future<void> insertMaterial(Material material) async {
    final db = await database;
    await db.insert('materials', {
      'id': material.id,
      'title': material.title,
      'description': material.description,
      'fileURL': material.fileURL,
      'type': material.type.index,
      'unlockCost': material.unlockCost,
      'likeCount': material.likeCount,
      'authorId': material.authorId,
      'courseId': material.courseId,
    });
  }

  @Deprecated('Usar getAllMaterials() em vez de getAllNotes()')
  static Future<List<Material>> getAllNotes() async {
    return getAllMaterials();
  }

  @Deprecated('Usar insertMaterial() em vez de insertNote()')
  static Future<void> insertNote(Material material) async {
    return insertMaterial(material);
  }

  @Deprecated('Usar getStudentById() em vez de getUserByStudentNumber()')
  static Future<Student?> getUserByStudentNumber(String studentNumber) async {
    return getStudentById(studentNumber);
  }

  @Deprecated('Usar updateCreditBalance() em vez de updateCredits()')
  static Future<void> updateCredits(String studentNumber, int newCredits) async {
    return updateCreditBalance(studentNumber, newCredits);
  }
}