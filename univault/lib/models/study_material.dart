import 'material_type.dart';

class StudyMaterial {
  final String id;
  final String title;
  final String description;
  final String fileURL;
  final MaterialType type;
  int unlockCost;
  int likeCount;
  List<String> likedBy;
  final String authorId;
  final String courseId;
  final String courseName;
  final String subjectName;

  StudyMaterial({
    required this.id,
    required this.title,
    required this.description,
    required this.fileURL,
    required this.type,
    this.unlockCost = 1,
    this.likeCount = 0,
    this.likedBy = const [],
    required this.authorId,
    required this.courseId,
    required this.courseName,
    required this.subjectName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'fileURL': fileURL,
      'type': type.index,
      'unlockCost': unlockCost,
      'likeCount': likeCount,
      'likedBy': likedBy,
      'authorId': authorId,
      'courseId': courseId,
      'courseName': courseName,
      'subjectName': subjectName,
    };
  }

  factory StudyMaterial.fromMap(Map<String, dynamic> map) {
    return StudyMaterial(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      fileURL: map['fileURL'],
      type: MaterialType.values[map['type']],
      unlockCost: map['unlockCost'],
      likeCount: map['likeCount'] ?? 0,
      likedBy: List<String>.from(map['likedBy'] ?? []),
      authorId: map['authorId'],
      courseId: map['courseId'],
      courseName: map['courseName'] ?? '',
      subjectName: map['subjectName'] ?? '',
    );
  }
}