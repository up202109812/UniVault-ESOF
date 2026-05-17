import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:univault/widgets/course_filter.dart';

void main() {
  final courses = ['L.EIC', 'L.EC', 'L.EM'];
  final subjects = ['AED', 'RCOM', 'Estruturas'];

  Widget wrap({
    required Function(String?, String?) onFilterChanged,
  }) =>
      MaterialApp(
        home: Scaffold(
          body: CourseFilter(
            courses: courses,
            subjects: subjects,
            onFilterChanged: onFilterChanged,
          ),
        ),
      );

  group('CourseFilter widget', () {
    testWidgets('renders two dropdowns', (tester) async {
      await tester.pumpWidget(wrap(onFilterChanged: (_, __) {}));
      expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(2));
    });

    testWidgets('course dropdown has all options + "all" option', (tester) async {
      await tester.pumpWidget(wrap(onFilterChanged: (_, __) {}));
      // Open the first dropdown (courses)
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();

      expect(find.text('Todos os cursos'), findsAtLeastNWidgets(1));
      for (final c in courses) {
        expect(find.text(c), findsAtLeastNWidgets(1));
      }
    });

    testWidgets('selecting a course calls onFilterChanged with that course', (tester) async {
      String? capturedCourse;
      String? capturedSubject;

      await tester.pumpWidget(wrap(
        onFilterChanged: (c, s) {
          capturedCourse = c;
          capturedSubject = s;
        },
      ));

      // Open course dropdown
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();

      // Select 'L.EIC'
      await tester.tap(find.text('L.EIC'));
      await tester.pumpAndSettle();

      expect(capturedCourse, 'L.EIC');
    });

    testWidgets('selecting course resets subject to null', (tester) async {
      String? capturedSubject = 'AED'; // pre-set

      await tester.pumpWidget(wrap(
        onFilterChanged: (_, s) => capturedSubject = s,
      ));

      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('L.EC'));
      await tester.pumpAndSettle();

      expect(capturedSubject, isNull);
    });
  });
}