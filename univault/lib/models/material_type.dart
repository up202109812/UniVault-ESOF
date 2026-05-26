enum MaterialType {
  pdf,
  docx,
  slides,
}

extension MaterialTypeExtension on MaterialType {
  String get displayName {
    switch (this) {
      case MaterialType.pdf:
        return 'PDF';
      case MaterialType.docx:
        return 'DOCX';
      case MaterialType.slides:
        return 'Slides';
    }
  }
}
