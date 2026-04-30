import 'package:flutter/material.dart';

class CourseFilter extends StatefulWidget {
  final List<String> courses;
  final List<String> subjects;
  final Function(String? selectedCourse, String? selectedSubject) onFilterChanged;

  const CourseFilter({
    super.key,
    required this.courses,
    required this.subjects,
    required this.onFilterChanged,
  });

  @override
  State<CourseFilter> createState() => _CourseFilterState();
}

class _CourseFilterState extends State<CourseFilter> {
  String? selectedCourse;
  String? selectedSubject;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            isExpanded: true,
            decoration: InputDecoration(
              hintText: 'Curso',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
            value: selectedCourse,
            items: [
              const DropdownMenuItem(
                value: null,
                child: Text('Todos os cursos', overflow: TextOverflow.ellipsis),
              ),
              ...widget.courses.map((course) => DropdownMenuItem(
                value: course,
                child: Text(course, overflow: TextOverflow.ellipsis),
              )),
            ],
            onChanged: (newValue) {
              setState(() {
                selectedCourse = newValue;
                selectedSubject = null;
              });
              widget.onFilterChanged(selectedCourse, selectedSubject);
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: DropdownButtonFormField<String>(
            isExpanded: true,
            decoration: InputDecoration(
              hintText: 'Disciplina',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            ),
            value: selectedSubject,
            items: [
              const DropdownMenuItem(
                value: null,
                child: Text('Todas as disciplinas', overflow: TextOverflow.ellipsis),
              ),
              ...widget.subjects.map((subject) => DropdownMenuItem(
                value: subject,
                child: Text(subject, overflow: TextOverflow.ellipsis),
              )),
            ],
            onChanged: (newValue) {
              setState(() => selectedSubject = newValue);
              widget.onFilterChanged(selectedCourse, selectedSubject);
            },
          ),
        ),
      ],
    );
  }
}