import 'material_type.dart';

class StudyMaterial {
  final String id;
  final String title;
  final String description;
  final String fileURL;
  final MaterialType type;
  int unlockCost;
  int likeCount;
  final String authorId;
  final String courseId;

  StudyMaterial({
    required this.id,
    required this.title,
    required this.description,
    required this.fileURL,
    required this.type,
    this.unlockCost = 5,
    this.likeCount = 0,
    required this.authorId,
    required this.courseId,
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
      'authorId': authorId,
      'courseId': courseId,
    };
  }

  // ← only change is here, adding null safety
  factory StudyMaterial.fromMap(Map<String, dynamic> map) {
    return StudyMaterial(
      id:          map['id'] ?? '',
      title:       map['title'] ?? '',
      description: map['description'] ?? '',
      fileURL:     map['fileURL'] ?? '',
      type:        MaterialType.values[(map['type'] as int?) ?? 0],
      unlockCost:  (map['unlockCost'] as int?) ?? 5,
      likeCount:   (map['likeCount'] as int?) ?? 0,
      authorId:    map['authorId'] ?? '',
      courseId:    map['courseId'] ?? '',
    );
  }
}
