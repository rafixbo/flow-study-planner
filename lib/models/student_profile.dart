class StudentProfile {
  String educationLevel; // 'SSC' or 'HSC'
  String? stream; // 'Science' | 'Commerce' | 'Arts' (HSC only)
  String? board;
  String? studentName;
  DateTime? examDate; // manually set by the student
  DateTime createdAt;

  StudentProfile({
    required this.educationLevel,
    this.stream,
    this.board,
    this.studentName,
    this.examDate,
    required this.createdAt,
  });

  StudentProfile copyWith({
    String? educationLevel,
    String? stream,
    String? board,
    String? studentName,
    DateTime? examDate,
    bool clearExamDate = false,
    bool clearStream = false,
  }) {
    return StudentProfile(
      educationLevel: educationLevel ?? this.educationLevel,
      stream: clearStream ? null : (stream ?? this.stream),
      board: board ?? this.board,
      studentName: studentName ?? this.studentName,
      examDate: clearExamDate ? null : (examDate ?? this.examDate),
      createdAt: createdAt,
    );
  }

  String get levelLabel =>
      educationLevel == 'HSC' ? (stream != null ? '$stream HSC' : 'HSC') : 'SSC';

  Map<String, dynamic> toJson() => {
        'educationLevel': educationLevel,
        'stream': stream,
        'board': board,
        'studentName': studentName,
        'examDate': examDate?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory StudentProfile.fromJson(Map<String, dynamic> j) => StudentProfile(
        educationLevel: j['educationLevel'] ?? 'SSC',
        stream: j['stream'],
        board: j['board'],
        studentName: j['studentName'] ?? j['name'],
        examDate: j['examDate'] != null ? DateTime.tryParse(j['examDate']) : null,
        createdAt: j['createdAt'] != null
            ? (DateTime.tryParse(j['createdAt']) ?? DateTime.now())
            : DateTime.now(),
      );
}
