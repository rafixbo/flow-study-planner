class StudySession {
  String id;
  String subjectId;
  String? chapterId;
  String title;
  DateTime date; // day only (time stored separately)
  int startMinute; // minutes from midnight, 0..1439
  int durationMinutes;
  String priority; // 'low' | 'medium' | 'high'
  bool isCompleted;
  int? actualMinutes;
  DateTime? completedAt;

  StudySession({
    required this.id,
    required this.subjectId,
    this.chapterId,
    required this.title,
    required this.date,
    required this.startMinute,
    required this.durationMinutes,
    this.priority = 'medium',
    this.isCompleted = false,
    this.actualMinutes,
    this.completedAt,
  });

  int get endMinute => startMinute + durationMinutes;

  String get startLabel => _fmt(startMinute);
  String get endLabel => _fmt(endMinute % (24 * 60));

  static String _fmt(int m) {
    final h = ((m ~/ 60) % 24).toString().padLeft(2, '0');
    final mm = (m % 60).toString().padLeft(2, '0');
    return '$h:$mm';
  }

  StudySession copyWith({
    String? subjectId,
    String? chapterId,
    String? title,
    DateTime? date,
    int? startMinute,
    int? durationMinutes,
    String? priority,
    bool? isCompleted,
    int? actualMinutes,
    DateTime? completedAt,
  }) {
    return StudySession(
      id: id,
      subjectId: subjectId ?? this.subjectId,
      chapterId: chapterId ?? this.chapterId,
      title: title ?? this.title,
      date: date ?? this.date,
      startMinute: startMinute ?? this.startMinute,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      actualMinutes: actualMinutes ?? this.actualMinutes,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'chapterId': chapterId,
        'title': title,
        'date': date.toIso8601String(),
        'startMinute': startMinute,
        'durationMinutes': durationMinutes,
        'priority': priority,
        'isCompleted': isCompleted,
        'actualMinutes': actualMinutes,
        'completedAt': completedAt?.toIso8601String(),
      };

  factory StudySession.fromJson(Map<String, dynamic> j) {
    // Tolerate the old v1 format (startHour/startMinute fields).
    int startMin = j['startMinute'] ?? 0;
    if (j['startHour'] != null) {
      startMin = ((j['startHour'] ?? 9) as int) * 60 + ((j['startMinute'] ?? 0) as int);
    }
    return StudySession(
      id: j['id'] ?? DateTime.now().microsecondsSinceEpoch.toString(),
      subjectId: j['subjectId'] ?? '',
      chapterId: j['chapterId'],
      title: j['title'] ?? 'Study session',
      date: j['date'] != null
          ? (DateTime.tryParse(j['date']) ?? DateTime.now())
          : DateTime.now(),
      startMinute: startMin,
      durationMinutes: j['durationMinutes'] ?? 60,
      priority: j['priority'] ?? 'medium',
      isCompleted: j['isCompleted'] ?? false,
      actualMinutes: j['actualMinutes'],
      completedAt:
          j['completedAt'] != null ? DateTime.tryParse(j['completedAt']) : null,
    );
  }
}
