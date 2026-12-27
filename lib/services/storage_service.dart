import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import '../models/student_profile.dart';
import '../models/subject.dart';
import '../models/chapter.dart';
import '../models/formula.dart';
import '../models/study_session.dart';
import '../models/routine_block.dart';

class StorageService {
  static const String _backupVersion = '1.0';

  // ---- Default seed data for SSC & HSC ----

  static List<Subject> get _sscSubjects => [
    Subject(id: 'ssc_bangla1', name: 'Bangla 1st Paper', level: 'SSC', color: '#ef4444', isCompulsory: true),
    Subject(id: 'ssc_bangla2', name: 'Bangla 2nd Paper', level: 'SSC', color: '#ef4444', isCompulsory: true),
    Subject(id: 'ssc_english1', name: 'English 1st Paper', level: 'SSC', color: '#3b82f6', isCompulsory: true),
    Subject(id: 'ssc_english2', name: 'English 2nd Paper', level: 'SSC', color: '#3b82f6', isCompulsory: true),
    Subject(id: 'ssc_math', name: 'Mathematics', level: 'SSC', color: '#10b981', isCompulsory: true),
    Subject(id: 'ssc_science', name: 'Science', level: 'SSC', color: '#f59e0b', isCompulsory: true),
    Subject(id: 'ssc_bgs', name: 'Bangladesh & Global Studies', level: 'SSC', color: '#8b5cf6', isCompulsory: true),
    Subject(id: 'ssc_religion', name: 'Religion', level: 'SSC', color: '#14b8a6', isCompulsory: true),
    Subject(id: 'ssc_ict', name: 'ICT', level: 'SSC', color: '#64748b', isCompulsory: true),
    Subject(id: 'ssc_peh', name: 'Physical Education & Health', level: 'SSC', color: '#f97316', isCompulsory: true),
  ];

  static List<Subject> get _hscScienceSubjects => [
    Subject(id: 'hsc_bangla', name: 'Bangla', level: 'HSC', stream: 'Science', color: '#ef4444', isCompulsory: true),
    Subject(id: 'hsc_english', name: 'English', level: 'HSC', stream: 'Science', color: '#3b82f6', isCompulsory: true),
    Subject(id: 'hsc_ict', name: 'ICT', level: 'HSC', stream: 'Science', color: '#64748b', isCompulsory: true),
    Subject(id: 'hsc_physics', name: 'Physics', level: 'HSC', stream: 'Science', color: '#a855f7', isCompulsory: true),
    Subject(id: 'hsc_chemistry', name: 'Chemistry', level: 'HSC', stream: 'Science', color: '#f97316', isCompulsory: true),
    Subject(id: 'hsc_biology', name: 'Biology', level: 'HSC', stream: 'Science', color: '#14b8a6', isCompulsory: true),
    Subject(id: 'hsc_hmath', name: 'Higher Math', level: 'HSC', stream: 'Science', color: '#10b981', isCompulsory: true),
  ];

  static List<Subject> get _hscCommerceSubjects => [
    Subject(id: 'hsc_bangla', name: 'Bangla', level: 'HSC', stream: 'Commerce', color: '#ef4444', isCompulsory: true),
    Subject(id: 'hsc_english', name: 'English', level: 'HSC', stream: 'Commerce', color: '#3b82f6', isCompulsory: true),
    Subject(id: 'hsc_ict', name: 'ICT', level: 'HSC', stream: 'Commerce', color: '#64748b', isCompulsory: true),
    Subject(id: 'hsc_accounting', name: 'Accounting', level: 'HSC', stream: 'Commerce', color: '#a855f7', isCompulsory: true),
    Subject(id: 'hsc_finance', name: 'Finance', level: 'HSC', stream: 'Commerce', color: '#f97316', isCompulsory: true),
    Subject(id: 'hsc_business', name: 'Business Management', level: 'HSC', stream: 'Commerce', color: '#14b8a6', isCompulsory: true),
    Subject(id: 'hsc_economics', name: 'Economics', level: 'HSC', stream: 'Commerce', color: '#10b981', isCompulsory: true),
  ];

  static List<Subject> get _hscArtsSubjects => [
    Subject(id: 'hsc_bangla', name: 'Bangla', level: 'HSC', stream: 'Arts', color: '#ef4444', isCompulsory: true),
    Subject(id: 'hsc_english', name: 'English', level: 'HSC', stream: 'Arts', color: '#3b82f6', isCompulsory: true),
    Subject(id: 'hsc_ict', name: 'ICT', level: 'HSC', stream: 'Arts', color: '#64748b', isCompulsory: true),
    Subject(id: 'hsc_history', name: 'History', level: 'HSC', stream: 'Arts', color: '#a855f7', isCompulsory: true),
    Subject(id: 'hsc_geography', name: 'Geography', level: 'HSC', stream: 'Arts', color: '#f97316', isCompulsory: true),
    Subject(id: 'hsc_civics', name: 'Civics', level: 'HSC', stream: 'Arts', color: '#14b8a6', isCompulsory: true),
    Subject(id: 'hsc_economics', name: 'Economics', level: 'HSC', stream: 'Arts', color: '#10b981', isCompulsory: true),
    Subject(id: 'hsc_socialwork', name: 'Social Work', level: 'HSC', stream: 'Arts', color: '#64748b', isCompulsory: true),
  ];

  // ---- Default chapters & formulas (seed data) ----

  static List<Chapter> _defaultChapters(List<Subject> subjects) {
    // Seed a few chapters per subject so the app isn't empty
    final chapters = <Chapter>[];
    int c = 0;
    for (final s in subjects) {
      for (int i = 1; i <= 3; i++) {
        chapters.add(Chapter(
          id: 'ch_${c++}',
          subjectId: s.id,
          name: 'Chapter $i',
          number: i,
          level: s.level,
          stream: s.stream,
          summary: 'Key topics for ${s.name} Chapter $i',
          isCompleted: false,
        ));
      }
    }
    return chapters;
  }

  static List<Formula> _defaultFormulas(List<Chapter> chapters) {
    final formulas = <Formula>[];
    int f = 0;
    for (final ch in chapters) {
      formulas.add(Formula(
        id: 'fm_${f++}',
        chapterId: ch.id,
        name: 'Core Formula',
        latex: 'E = mc^2',
        variables: 'E = energy, m = mass, c = speed of light',
        isBookmarked: false,
      ));
    }
    return formulas;
  }

  // ---- File paths ----

  Future<Directory> get _appDir async => await getApplicationDocumentsDirectory();

  Future<String> get _profilePath async => (await _appDir).path + '/profile.json';
  Future<String> get _subjectsPath async => (await _appDir).path + '/subjects.json';
  Future<String> get _chaptersPath async => (await _appDir).path + '/chapters.json';
  Future<String> get _formulasPath async => (await _appDir).path + '/formulas.json';
  Future<String> get _sessionsPath async => (await _appDir).path + '/sessions.json';
  Future<String> get _routinePath async => (await _appDir).path + '/routine.json';

  // ---- Save all ----

  Future<void> saveAll({
    required StudentProfile profile,
    required List<Subject> subjects,
    required List<Chapter> chapters,
    required List<Formula> formulas,
    required List<StudySession> sessions,
    required List<RoutineBlock> routine,
  }) async {
    final dir = await _appDir;
    await File('${dir.path}/profile.json').writeAsString(jsonEncode(profile.toJson()));
    await File('${dir.path}/subjects.json').writeAsString(jsonEncode(subjects.map((e) => e.toJson()).toList()));
    await File('${dir.path}/chapters.json').writeAsString(jsonEncode(chapters.map((e) => e.toJson()).toList()));
    await File('${dir.path}/formulas.json').writeAsString(jsonEncode(formulas.map((e) => e.toJson()).toList()));
    await File('${dir.path}/sessions.json').writeAsString(jsonEncode(sessions.map((e) => e.toJson()).toList()));
    await File('${dir.path}/routine.json').writeAsString(jsonEncode(routine.map((e) => e.toJson()).toList()));
  }

  // ---- Load all ----

  Future<AppData> loadAll() async {
    final dir = await _appDir;

    StudentProfile profile;
    try {
      profile = StudentProfile.fromJson(jsonDecode(await File('${dir.path}/profile.json').readAsString()));
    } catch (_) {
      profile = StudentProfile(educationLevel: 'SSC', createdAt: DateTime.now());
    }

    List<Subject> subjects = [];
    try {
      final list = jsonDecode(await File('${dir.path}/subjects.json').readAsString()) as List;
      subjects = list.map((e) => Subject.fromJson(e)).toList();
    } catch (_) {
      subjects = profile.educationLevel == 'HSC'
          ? (profile.stream == 'Commerce' ? _hscCommerceSubjects : profile.stream == 'Arts' ? _hscArtsSubjects : _hscScienceSubjects)
          : _sscSubjects;
    }

    List<Chapter> chapters = [];
    try {
      final list = jsonDecode(await File('${dir.path}/chapters.json').readAsString()) as List;
      chapters = list.map((e) => Chapter.fromJson(e)).toList();
    } catch (_) {
      chapters = _defaultChapters(subjects);
    }

    List<Formula> formulas = [];
    try {
      final list = jsonDecode(await File('${dir.path}/formulas.json').readAsString()) as List;
      formulas = list.map((e) => Formula.fromJson(e)).toList();
    } catch (_) {
      formulas = _defaultFormulas(chapters);
    }

    List<StudySession> sessions = [];
    try {
      final list = jsonDecode(await File('${dir.path}/sessions.json').readAsString()) as List;
      sessions = list.map((e) => StudySession.fromJson(e)).toList();
    } catch (_) {}

    List<RoutineBlock> routine = [];
    try {
      final list = jsonDecode(await File('${dir.path}/routine.json').readAsString()) as List;
      routine = list.map((e) => RoutineBlock.fromJson(e)).toList();
    } catch (_) {}

    return AppData(
      profile: profile,
      subjects: subjects,
      chapters: chapters,
      formulas: formulas,
      sessions: sessions,
      routine: routine,
    );
  }

  // ---- Export backup JSON ----

  Future<String> exportBackup(AppData data) async {
    final bundle = {
      'version': _backupVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': data.profile.toJson(),
      'subjects': data.subjects.map((e) => e.toJson()).toList(),
      'chapters': data.chapters.map((e) => e.toJson()).toList(),
      'formulas': data.formulas.map((e) => e.toJson()).toList(),
      'sessions': data.sessions.map((e) => e.toJson()).toList(),
      'routine': data.routine.map((e) => e.toJson()).toList(),
    };
    final jsonStr = jsonEncode(bundle);
    final dir = await _appDir;
    final file = File('${dir.path}/flow_backup_${DateTime.now().millisecondsSinceEpoch}.json');
    await file.writeAsString(jsonStr);
    return file.path;
  }

  // ---- Share backup via Android share sheet ----

  Future<void> shareBackup(String filePath) async {
    await Share.shareXFiles([XFile(filePath)], text: 'Flow Study Planner Backup');
  }

  // ---- Import backup from file picker ----

  Future<AppData?> importBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return null;

    final file = File(result.files.single.path!);
    final jsonStr = await file.readAsString();
    final bundle = jsonDecode(jsonStr) as Map<String, dynamic>;

    try {
      final profile = StudentProfile.fromJson(bundle['profile'] ?? {});
      final subjects = (bundle['subjects'] as List).map((e) => Subject.fromJson(e)).toList();
      final chapters = (bundle['chapters'] as List).map((e) => Chapter.fromJson(e)).toList();
      final formulas = (bundle['formulas'] as List).map((e) => Formula.fromJson(e)).toList();
      final sessions = (bundle['sessions'] as List).map((e) => StudySession.fromJson(e)).toList();
      final routine = (bundle['routine'] as List).map((e) => RoutineBlock.fromJson(e)).toList();

      await saveAll(
        profile: profile,
        subjects: subjects,
        chapters: chapters,
        formulas: formulas,
        sessions: sessions,
        routine: routine,
      );

      return AppData(
        profile: profile,
        subjects: subjects,
        chapters: chapters,
        formulas: formulas,
        sessions: sessions,
        routine: routine,
      );
    } catch (e) {
      throw Exception('Invalid backup file: $e');
    }
  }
}

class AppData {
  StudentProfile profile;
  List<Subject> subjects;
  List<Chapter> chapters;
  List<Formula> formulas;
  List<StudySession> sessions;
  List<RoutineBlock> routine;

  AppData({
    required this.profile,
    required this.subjects,
    required this.chapters,
    required this.formulas,
    required this.sessions,
    required this.routine,
  });
}
