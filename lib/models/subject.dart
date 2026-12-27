class Subject {
  String id;
  String name;
  String level; // 'SSC' or 'HSC'
  String? stream; // 'Science', 'Commerce', 'Arts'
  String color; // hex color
  bool isCompulsory;
  double syllabusCompletion; // 0.0 to 1.0

  Subject({
    required this.id,
    required this.name,
    required this.level,
    this.stream,
    required this.color,
    this.isCompulsory = true,
    this.syllabusCompletion = 0.0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'level': level,
    'stream': stream,
    'color': color,
    'isCompulsory': isCompulsory,
    'syllabusCompletion': syllabusCompletion,
  };

  factory Subject.fromJson(Map<String, dynamic> j) => Subject(
    id: j['id'],
    name: j['name'],
    level: j['level'] ?? 'SSC',
    stream: j['stream'],
    color: j['color'] ?? '#6366f1',
    isCompulsory: j['isCompulsory'] ?? true,
    syllabusCompletion: (j['syllabusCompletion'] ?? 0.0).toDouble(),
  );
}
