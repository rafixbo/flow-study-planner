class Chapter {
  String id;
  String subjectId;
  String name;
  int number;
  String level; // 'SSC' or 'HSC'
  String? stream;
  String summary;
  bool isCompleted;

  Chapter({
    required this.id,
    required this.subjectId,
    required this.name,
    required this.number,
    required this.level,
    this.stream,
    required this.summary,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'subjectId': subjectId,
    'name': name,
    'number': number,
    'level': level,
    'stream': stream,
    'summary': summary,
    'isCompleted': isCompleted,
  };

  factory Chapter.fromJson(Map<String, dynamic> j) => Chapter(
    id: j['id'],
    subjectId: j['subjectId'],
    name: j['name'],
    number: j['number'] ?? 0,
    level: j['level'] ?? 'SSC',
    stream: j['stream'],
    summary: j['summary'] ?? '',
    isCompleted: j['isCompleted'] ?? false,
  );
}
