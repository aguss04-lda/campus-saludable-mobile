class HealthRecord {
  final int? id;
  final String date;
  final double sleepHours;
  final String eatingHabits;
  final String mood;
  final String exercise;
  final int studentId;
  
  HealthRecord({
    this.id,
    required this.date,
    required this.sleepHours,
    required this.eatingHabits,
    required this.mood,
    required this.exercise,
    required this.studentId,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'sleepHours': sleepHours,
      'eatingHabits': eatingHabits,
      'mood': mood,
      'exercise': exercise,
      'studentId': studentId,
    };
  }
  
  factory HealthRecord.fromMap(Map<String, dynamic> map) {
    return HealthRecord(
      id: map['id'],
      date: map['date'] ?? '',
      sleepHours: (map['sleepHours'] ?? 0).toDouble(),
      eatingHabits: map['eatingHabits'] ?? '',
      mood: map['mood'] ?? '',
      exercise: map['exercise'] ?? '',
      studentId: map['studentId'] ?? 0,
    );
  }
}
