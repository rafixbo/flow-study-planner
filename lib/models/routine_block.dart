class RoutineBlock {
  String id;
  int dayOfWeek; // 1=Mon ... 7=Sun
  int startHour;
  int startMinute;
  int endHour;
  int endMinute;
  String title;
  String type; // 'routine' or 'study'
  String? subjectId;
  String? chapterId;
  String icon;
  String color;
  bool isActive;

  RoutineBlock({
    required this.id,
    required this.dayOfWeek,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.title,
    required this.type,
    this.subjectId,
    this.chapterId,
    required this.icon,
    required this.color,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'dayOfWeek': dayOfWeek,
    'startHour': startHour,
    'startMinute': startMinute,
    'endHour': endHour,
    'endMinute': endMinute,
    'title': title,
    'type': type,
    'subjectId': subjectId,
    'chapterId': chapterId,
    'icon': icon,
    'color': color,
    'isActive': isActive,
  };

  factory RoutineBlock.fromJson(Map<String, dynamic> j) => RoutineBlock(
    id: j['id'],
    dayOfWeek: j['dayOfWeek'] ?? 1,
    startHour: j['startHour'] ?? 9,
    startMinute: j['startMinute'] ?? 0,
    endHour: j['endHour'] ?? 10,
    endMinute: j['endMinute'] ?? 0,
    title: j['title'],
    type: j['type'] ?? 'routine',
    subjectId: j['subjectId'],
    chapterId: j['chapterId'],
    icon: j['icon'] ?? 'access_alarm',
    color: j['color'] ?? '#6366f1',
    isActive: j['isActive'] ?? true,
  );
}
