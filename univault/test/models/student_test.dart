import 'package:flutter_test/flutter_test.dart';
import 'package:univault/models/student.dart';

// Student model defaults

void main() {
  group('Student model', () {
    test('default creditBalance is 5', () {
      final student = Student(id: 'u1', name: 'Alice', email: 'alice@fe.up.pt');
      expect(student.creditBalance, 5);
    });

    test('custom creditBalance is respected', () {
      final student = Student(id: 'u2', name: 'Bob', email: 'bob@fe.up.pt', creditBalance: 20);
      expect(student.creditBalance, 20);
    });

    test('creditBalance is mutable', () {
      final student = Student(id: 'u3', name: 'Carol', email: 'carol@fe.up.pt');
      student.creditBalance += 10;
      expect(student.creditBalance, 15);
      student.creditBalance -= 3;
      expect(student.creditBalance, 12);
    });
  });
}