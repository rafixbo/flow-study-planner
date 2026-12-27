class RoutineBlock {
  String id;
  int dayOfWeek; // 1 = Monday .. 7 = Sunday (Dart weekday)
  int startMinute; // minutes from midnight
  int endMinute;
  String title;
  String type; // 'routine' | 'study'
  String? subjectId;
  String? chapterId;

  RoutineBlock({
    required this.id,
    required this.dayOfWeek,
    required this.startMinute,
    required this.endMinute,
    required this.title,
    required this.type,
    this.subjectId,
    this.chapterId,
  });

  static String fmt(int m) {
    final h = ((m ~/ 60) % 24).toString().padLeft(2, '0');
    final mm = (m % 60).toString().padLeft(2, '0');
    return '$h:$mm';
  }

  String get rangeLabel => '${fmt(startMinute)} – ${fmt(endMinute)}';

  RoutineBlock copyWith({
    int? dayOfWeek,
    int? startMinute,
    int? endMinute,
    String? title,
    String? type,
    String? subjectId,
    String? chapterId,
  }) {
    return RoutineBlock(
      id: id,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startMinute: startMinute ?? this.startMinute,
      endMinute: endMinute ?? this.endMinute,
      title: title ?? this.title,
      type: type ?? this.type,
      subjectId: subjectId ?? this.subjectId,
      chapterId: chapterId ?? this.chapterId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'dayOfWeek': dayOfWeek,
        'startMinute': startMinute,
        'endMinute': endMinute,
        'title': title,
        'type': type,
        'subjectId': subjectId,
        'chapterId': chapterId,
      };

  factory RoutineBlock.fromJson(Map<String, dynamic> j) {
    // Tolerate old v1 format (startHour/startMinute/endHour/endMinute).
    int s = j['startMinute'] ?? 0;
    int e = j['endMinute'] ?? (s + 60);
    if (j['startHour'] != null) {
      s = ((j['startHour'] ?? 9) as int) * 60 + ((j['startMinute'] ?? 0) as int);
    }
    if (j['endHour'] != null) {
      e = ((j['endHour'] ?? 10) as int) * 60 + ((j['endMinute'] ?? 0) as int);
    }
    return RoutineBlock(
      id: j['id'] ?? DateTime.now().microsecondsSinceEpoch.toString(),
      dayOfWeek: j['dayOfWeek'] ?? 1,
      startMinute: s,
      endMinute: e,
      title: j['title'] ?? 'Block',
      type: j['type'] ?? 'routine',
      subjectId: j['subjectId'],
      chapterId: j['chapterId'],
    );
  }
}
