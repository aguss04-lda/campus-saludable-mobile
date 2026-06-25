class Student {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String career;
  final int studyHours;
  final int achievements;
  final int coins;
  final String theme;
  
  Student({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.career,
    this.studyHours = 0,
    this.achievements = 0,
    this.coins = 0,
    this.theme = 'light',
  });
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'career': career,
      'studyHours': studyHours,
      'achievements': achievements,
      'coins': coins,
      'theme': theme,
    };
  }
  
  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'],
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      career: map['career'] ?? '',
      studyHours: map['studyHours'] ?? 0,
      achievements: map['achievements'] ?? 0,
      coins: map['coins'] ?? 0,
      theme: map['theme'] ?? 'light',
    );
  }
}
