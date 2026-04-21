class User {
  final String studentNumber; // número de estudante da feup
  final String name;
  final String email; // email @up.pt
  int credits;    

  User({
    required this.studentNumber,
    required this.name,
    required this.email,
    this.credits = 5,
  });
}
