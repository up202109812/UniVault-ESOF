import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/material.dart';
import '../models/student.dart';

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
      version: 1,
      onCreate: _onCreate,
    );
  }

  // tableas
  static Future<void> _onCreate(Database db, int version) async {
    // tabela dos users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        studentNumber TEXT NOT NULL,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        credits INTEGER DEFAULT 5
      )
    ''');

    // tabela dos resumos
    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        keyword TEXT NOT NULL,
        price INTEGER NOT NULL,
        preview TEXT NOT NULL,
        fullContent TEXT NOT NULL,
        author TEXT NOT NULL,
        course TEXT NOT NULL,
        subject TEXT NOT NULL,
        unlocked INTEGER DEFAULT 0
      )
    ''');

    // APENAS PARA TESTAR
    await db.insert('notes', {
      'title': 'LEGI Mecânica dos Fluídos',
      'keyword': 'mecanica',
      'price': 5,
      'preview': 'Resumo sobre mecânica dos fluídos...',
      'fullContent': 'Conteúdo completo sobre mecânica dos fluídos.',
      'author': 'Alberto Costa',
      'course': 'LEGI',
      'subject': 'Mecânica dos Fluídos',
    });

    await db.insert('notes', {
      'title': 'Análise Matemática LEGI',
      'keyword': 'analise',
      'price': 3,
      'preview': 'Resumo sobre análise matemática...',
      'fullContent': 'Conteúdo completo sobre análise matemática.',
      'author': 'Joana Campos',
      'course': 'LEGI',
      'subject': 'Análise Matemática',
    });

    await db.insert('notes', {
      'title': 'Programação - Arrays',
      'keyword': 'arrays',
      'price': 5,
      'preview': 'Resumo sobre arrays em programação...',
      'fullContent': 'Conteúdo completo sobre arrays na programação.',
      'author': 'João Silva',
      'course': 'LEIC',
      'subject': 'Programação',
    });

    await db.insert('notes', {
      'title': 'ESof - Padrões de Design',
      'keyword': 'design patterns',
      'price': 7,
      'preview': 'Todos os padrões de design explicados com exemplos práticos em Java e UML.',
      'fullContent': 'Conteúdo completo sobre padrões de design.',
      'author': 'João Silva',
      'course': 'LEIC',
      'subject': 'Engenharia de Software',
    });

    await db.insert('notes', {
      'title': 'LBAW - Bases de Dados',
      'keyword': 'bases de dados',
      'price': 4,
      'preview': 'Resumo sobre bases de dados e aplicações web...',
      'fullContent': 'Conteúdo completo sobre bases de dados.',
      'author': 'Maria Santos',
      'course': 'LEIC',
      'subject': 'LBAW',
    });
  }

  static Future<List<Material>> getAllNotes() async {
    final db = await database;
    final maps = await db.query('notes');
    return maps.map((map) => Note(
      title: map['title'] as String,
      keyword: map['keyword'] as String,
      price: map['price'] as int,
      preview: map['preview'] as String,
      fullContent: map['fullContent'] as String,
      author: map['author'] as String,
      course: map['course'] as String,
      subject: map['subject'] as String,
      unlocked: (map['unlocked'] as int) == 1,
    )).toList();
  }

  static Future<User?> getUserByStudentNumber(String studentNumber) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'studentNumber = ?',
      whereArgs: [studentNumber],
    );
    if (maps.isEmpty) return null;
    final map = maps.first;
    return User(
      studentNumber: map['studentNumber'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      credits: map['credits'] as int,
    );
  }

  static Future<void> updateCredits(String studentNumber, int newCredits) async {
    final db = await database;
    await db.update(
      'users',
      {'credits': newCredits},
      where: 'studentNumber = ?',
      whereArgs: [studentNumber],
    );
  }

  static Future<void> insertNote(Note note) async {
    final db = await database;
    await db.insert('notes', {
      'title': note.title,
      'keyword': note.keyword,
      'price': note.price,
      'preview': note.preview,
      'fullContent': note.fullContent,
      'author': note.author,
      'course': note.course,
      'subject': note.subject,
    });
  }
}