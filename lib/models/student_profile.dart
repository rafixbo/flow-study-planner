class StudentProfile {
  String educationLevel; // 'SSC' or 'HSC'
  String? stream; // 'Science', 'Commerce', 'Arts' (HSC only)
  String? board;
  DateTime? examDate; // manually set
  String theme; // 'dark' or 'light'
  DateTime createdAt;

  StudentProfile({
    required this.educationLevel,
    this.stream,
    this.board,
    this.examDate,
    this.theme = 'dark',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'educationLevel': educationLevel,
    'stream': stream,
    'board': board,
    'examDate': examDate?.toIso8601String(),
    'theme': theme,
    'createdAt': createdAt.toIso8601String(),
  };

  factory StudentProfile.fromJson(Map<String, dynamic> j) => StudentProfile(
    educationLevel: j['educationLevel'] ?? 'SSC',
    stream: j['stream'],
    board: j['board'],
    examDate: j['examDate'] != null ? DateTime.parse(j['examDate']) : null,
    theme: j['theme'] ?? 'dark',
    createdAt: j['createdAt'] != null ? DateTime.parse(j['createdAt']) : DateTime.now(),
  );
}
