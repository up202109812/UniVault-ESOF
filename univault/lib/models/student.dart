class Student {
  final String id;
  final String name;
  final String email;
  int creditBalance;

  Student({
    required this.id,
    required this.name,
    required this.email,
    this.creditBalance = 5,
  });
}
