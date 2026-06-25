class StudySession {
  final int? id;
  final int userId;
  final String subject;
  final int duration;
  final DateTime date;
  final bool completed;
  final int? coinsEarned;

  StudySession({
    this.id,
    required this.userId,
    required this.subject,
    required this.duration,
    required this.date,
    this.completed = false,
    this.coinsEarned,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'subject': subject,
      'duration': duration,
      'date': date.toIso8601String(),
      'completed': completed ? 1 : 0,
      'coins_earned': coinsEarned,
    };
  }

  factory StudySession.fromMap(Map<String, dynamic> map) {
    return StudySession(
      id: map['id'],
      userId: map['user_id'],
      subject: map['subject'],
      duration: map['duration'],
      date: DateTime.parse(map['date']),
      completed: map['completed'] == 1,
      coinsEarned: map['coins_earned'],
    );
  }
}
