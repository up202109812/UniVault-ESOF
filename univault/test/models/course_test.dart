import 'package:flutter_test/flutter_test.dart';
import 'package:univault/models/course.dart';

// Course model serialization

void main() {
  group('Course model', () {
    final sampleMap = {
      'id': 'leic_prog',
      'name': 'Programação',
      'courseCode': 'PROG',
      'academicYear': '2024/2025',
      'semester': '1',
    };

    test('fromMap constructs correct Course', () {
      final course = Course.fromMap(sampleMap);
      expect(course.id, 'leic_prog');
      expect(course.name, 'Programação');
      expect(course.courseCode, 'PROG');
      expect(course.academicYear, '2024/2025');
      expect(course.semester, '1');
    });

    test('toMap produces correct map', () {
      final course = Course(
        id: 'leic_prog',
        name: 'Programação',
        courseCode: 'PROG',
        academicYear: '2024/2025',
        semester: '1',
      );
      final map = course.toMap();
      expect(map, equals(sampleMap));
    });

    test('toMap → fromMap round-trip is lossless', () {
      final original = Course.fromMap(sampleMap);
      final restored = Course.fromMap(original.toMap());
      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.courseCode, original.courseCode);
      expect(restored.academicYear, original.academicYear);
      expect(restored.semester, original.semester);
    });
  });
}
