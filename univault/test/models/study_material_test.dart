import 'package:flutter_test/flutter_test.dart';
import 'package:univault/models/study_material.dart';
import 'package:univault/models/material_type.dart';

// StudyMaterial serialization + edge cases

void main() {
  group('StudyMaterial model', () {
    final sampleMap = {
      'id': 'mat_001',
      'title': 'Resumo AED',
      'description': 'Resumo completo de AED',
      'fileURL': 'https://example.com/file.pdf',
      'type': 0, // MaterialType.pdf
      'unlockCost': 5,
      'likeCount': 3,
      'likedBy': ['user_a', 'user_b', 'user_c'],
      'authorId': 'author_001',
      'courseId': 'leic',
      'courseName': 'L.EIC — Eng. Informática e Computação',
      'subjectName': 'Algoritmos e Estruturas de Dados',
    };

    test('fromMap constructs correct StudyMaterial', () {
      final m = StudyMaterial.fromMap(sampleMap);
      expect(m.id, 'mat_001');
      expect(m.title, 'Resumo AED');
      expect(m.type, MaterialType.pdf);
      expect(m.unlockCost, 5);
      expect(m.likeCount, 3);
      expect(m.likedBy, ['user_a', 'user_b', 'user_c']);
      expect(m.authorId, 'author_001');
      expect(m.courseId, 'leic');
      expect(m.subjectName, 'Algoritmos e Estruturas de Dados');
    });

    test('toMap produces correct map', () {
      final m = StudyMaterial.fromMap(sampleMap);
      final map = m.toMap();
      expect(map['id'], 'mat_001');
      expect(map['type'], 0);
      expect(map['likedBy'], ['user_a', 'user_b', 'user_c']);
    });

    test('toMap → fromMap round-trip is lossless', () {
      final original = StudyMaterial.fromMap(sampleMap);
      final restored = StudyMaterial.fromMap(original.toMap());
      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.type, original.type);
      expect(restored.likeCount, original.likeCount);
      expect(restored.likedBy, original.likedBy);
    });

    test('defaults for missing optional fields do not crash', () {
      final minimalMap = {
        'id': 'mat_002',
        'title': 'Test',
        'description': '',
        'fileURL': '',
        'type': 1,
        'unlockCost': 5,
        'likeCount': null,   // missing — should default to 0
        'likedBy': null,     // missing — should default to []
        'authorId': 'u1',
        'courseId': 'leic',
        'courseName': null,  // missing — should default to ''
        'subjectName': null, // missing — should default to ''
      };
      final m = StudyMaterial.fromMap(minimalMap);
      expect(m.likeCount, 0);
      expect(m.likedBy, isEmpty);
      expect(m.courseName, '');
      expect(m.subjectName, '');
    });

    test('all three MaterialType values are mapped correctly', () {
      for (final type in MaterialType.values) {
        final map = {...sampleMap, 'type': type.index};
        final m = StudyMaterial.fromMap(map);
        expect(m.type, type);
        expect(m.toMap()['type'], type.index);
      }
    });
  });
}