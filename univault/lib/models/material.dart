class Material {
  final String title;
  final String keyword;
  final int price;
  final String preview;
  final String fullContent;
  final String author;
  final String course;
  final String subject;
  bool unlocked;

  Material({
    required this.title,
    required this.keyword,
    required this.price,
    required this.preview,
    required this.fullContent,
    required this.author,
    required this.course,
    required this.subject,
    this.unlocked = false,
  });
}