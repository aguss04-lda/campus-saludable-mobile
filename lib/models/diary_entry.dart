class DiaryEntry {
  final int? id;
  final String date;
  final String time;
  final String content;
  final String? imagePath;
  final int studentId;
  
  DiaryEntry({
    this.id,
    required this.date,
    required this.time,
    required this.content,
    this.imagePath,
    required this.studentId,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'time': time,
      'content': content,
      'imagePath': imagePath,
      'studentId': studentId,
    };
  }
  
  factory DiaryEntry.fromMap(Map<String, dynamic> map) {
    return DiaryEntry(
      id: map['id'],
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      content: map['content'] ?? '',
      imagePath: map['imagePath'],
      studentId: map['studentId'] ?? 0,
    );
  }
}
