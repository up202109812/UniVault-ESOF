// Unit tests for the upload form validation logic in UploadScreen.

import 'package:flutter_test/flutter_test.dart';

// ── Replicated validation (mirrors _upload() guards) ─────────────────────────

class _Degree {
  final String id;
  final String name;
  const _Degree(this.id, this.name);
}

class _Course {
  final String id;
  final String name;
  final String degreeId;
  const _Course(this.id, this.name, this.degreeId);
}
String? validateUploadForm({
  required String title,
  // ignore: library_private_types_in_public_api
  required _Degree? degree,
  // ignore: library_private_types_in_public_api
  required _Course? course,
  required bool hasFile,
}) {
  if (title.isEmpty) return 'Adiciona um título.';
  if (degree == null) return 'Seleciona uma licenciatura.';
  if (course == null) return 'Seleciona uma disciplina.';
  if (!hasFile) return 'Seleciona um ficheiro.';
  return null;
}

void main() {
  const validDegree = _Degree('leic', 'L.EIC');
  const validCourse = _Course('leic_aed', 'AED', 'leic');

  group('validateUploadForm', () {
    test('all fields valid returns null', () {
      expect(
        validateUploadForm(
          title: 'Resumo AED',
          degree: validDegree,
          course: validCourse,
          hasFile: true,
        ),
        isNull,
      );
    });

    test('missing title returns error', () {
      expect(
        validateUploadForm(
          title: '',
          degree: validDegree,
          course: validCourse,
          hasFile: true,
        ),
        isNotNull,
      );
    });

    test('missing degree returns error', () {
      expect(
        validateUploadForm(
          title: 'Resumo AED',
          degree: null,
          course: validCourse,
          hasFile: true,
        ),
        isNotNull,
      );
    });

    test('missing course returns error', () {
      expect(
        validateUploadForm(
          title: 'Resumo AED',
          degree: validDegree,
          course: null,
          hasFile: true,
        ),
        isNotNull,
      );
    });

    test('missing file returns error', () {
      expect(
        validateUploadForm(
          title: 'Resumo AED',
          degree: validDegree,
          course: validCourse,
          hasFile: false,
        ),
        isNotNull,
      );
    });

    test('title with only whitespace is effectively empty', () {
      // The UI calls .trim() before validation
      final trimmed = '   '.trim();
      expect(
        validateUploadForm(
          title: trimmed,
          degree: validDegree,
          course: validCourse,
          hasFile: true,
        ),
        isNotNull,
      );
    });

    test('error priority: title checked before degree', () {
      final error = validateUploadForm(
        title: '',
        degree: null,
        course: null,
        hasFile: false,
      );
      expect(error, contains('título'));
    });
  });
}