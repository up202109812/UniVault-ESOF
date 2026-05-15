import 'package:flutter_test/flutter_test.dart';
import 'package:univault/models/course_data.dart';

// availableDegrees constants

void main() {
  group('availableDegrees', () {
    test('contains at least 9 degrees', () {
      expect(availableDegrees.length, greaterThanOrEqualTo(9));
    });

    test('L.EIC degree exists with correct code', () {
      final leic = availableDegrees.firstWhere((d) => d.id == 'leic');
      expect(leic.code, 'L.EIC');
    });

    test('all degrees have non-empty id, name, and code', () {
      for (final d in availableDegrees) {
        expect(d.id, isNotEmpty, reason: 'id is empty for ${d.name}');
        expect(d.name, isNotEmpty, reason: 'name is empty for ${d.id}');
        expect(d.code, isNotEmpty, reason: 'code is empty for ${d.id}');
      }
    });

    test('degree ids are unique', () {
      final ids = availableDegrees.map((d) => d.id).toList();
      expect(ids.toSet().length, ids.length);
    });
  });
}