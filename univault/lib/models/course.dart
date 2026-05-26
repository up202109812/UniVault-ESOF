class Course {
  final String id;
  final String name;
  final String courseCode;
  final String academicYear;
  final String semester;

  Course({
    required this.id,
    required this.name,
    required this.courseCode,
    required this.academicYear,
    required this.semester,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'courseCode': courseCode,
      'academicYear': academicYear,
      'semester': semester,
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'],
      name: map['name'],
      courseCode: map['courseCode'],
      academicYear: map['academicYear'],
      semester: map['semester'],
    );
  }
}
