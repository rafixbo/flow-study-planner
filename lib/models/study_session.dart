class StudySession {
  String id;
  String subjectId;
  String? chapterId;
  String title;
  DateTime date;
  int startHour; // 0-23
  int startMinute; // 0-59
  int durationMinutes;
  String priority; // 'low', 'medium', 'high'
  bool isCompleted;
  DateTime? completedAt;

  StudySession({
    required this.id,
    required this.subjectId,
    this.chapterId,
    required this.title,
    required this.date,
    required this.startHour,
    required this.startMinute,
    required this.durationMinutes,
    this.priority = 'medium',
    this.isCompleted = false,
    this.completedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'subjectId': subjectId,
    'chapterId': chapterId,
    'title': title,
    'date': date.toIso8601String(),
    'startHour': startHour,
    'startMinute': startMinute,
    'durationMinutes': durationMinutes,
    'priority': priority,
    'isCompleted': isCompleted,
    'completedAt': completedAt?.toIso8601String(),
  };

  factory StudySession.fromJson(Map<String, dynamic> j) => StudySession(
    id: j['id'],
    subjectId: j['subjectId'],
    chapterId: j['chapterId'],
    title: j['title'],
    date: j['date'] != null ? DateTime.parse(j['date']) : DateTime.now(),
    startHour: j['startHour'] ?? 9,
    startMinute: j['startMinute'] ?? 0,
    durationMinutes: j['durationMinutes'] ?? 60,
    priority: j['priority'] ?? 'medium',
    isCompleted: j['isCompleted'] ?? false,
    completedAt: j['completedAt'] != null ? DateTime.parse(j['completedAt']) : null,
  );
}
