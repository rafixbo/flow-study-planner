import 'package:flutter/material.dart';
import '../models/app_data.dart';
import '../models/student_profile.dart';
import '../models/study_session.dart';
import '../models/routine_block.dart';
import '../data/curriculum.dart';
import '../services/storage_service.dart';

/// Single source of truth. Every screen listens to this; every
/// button mutates through here so changes persist instantly.
class AppController extends ChangeNotifier {
  AppController._();
  static final AppController instance = AppController._();

  final StorageService _storage = StorageService();
  UserData? _data;
  bool loading = true;

  UserData? get data => _data;
  bool get hasProfile => _data?.profile != null;
  StudentProfile? get profile => _data?.profile;

  ThemeMode get themeMode {
    switch (_data?.themeMode ?? 'dark') {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.dark;
    }
  }

  int get pomoMin => _data?.pomoMin ?? 25;

  List<SubjectDef> get subjects => Curriculum.subjectsForProfile(profile);

  List<ChapterDef> chaptersFor(String subjectId) =>
      Curriculum.chaptersForSubject(subjectId);

  List<ChapterDef> get allMyChapters {
    final ids = subjects.map((s) => s.id).toSet();
    return Curriculum.allChapters.where((c) => ids.contains(c.subjectId)).toList();
  }

  int get totalChapters => allMyChapters.length;
  int get doneChapters =>
      allMyChapters.where((c) => _data?.chapterDone.contains(c.id) ?? false).length;
  double get syllabusProgress => totalChapters == 0 ? 0 : doneChapters / totalChapters;

  Future<void> load() async {
    try {
      _data = await _storage.load();
    } catch (_) {
      _data = null;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> _commit() async {
    notifyListeners();
    try {
      if (_data != null) await _storage.save(_data!);
    } catch (_) {}
  }

  // ------------------------------------------------------------- onboarding
  Future<void> completeOnboarding(StudentProfile p) async {
    _data ??= UserData();
    _data!.profile = p;
    await _commit();
  }

  Future<void> updateProfile(StudentProfile p) async {
    if (_data == null) return;
    _data!.profile = p;
    await _commit();
  }

  // ---------------------------------------------------------------- settings
  Future<void> setThemeMode(String mode) async {
    if (_data == null) return;
    _data!.settings['themeMode'] = mode;
    await _commit();
  }

  Future<void> setPomoMin(int minutes) async {
    if (_data == null) return;
    _data!.settings['pomoMin'] = minutes.toString();
    await _commit();
  }

  Future<void> setExamDate(DateTime? date) async {
    if (_data?.profile == null) return;
    _data!.profile = _data!.profile!.copyWith(
      examDate: date,
      clearExamDate: date == null,
    );
    await _commit();
  }

  // -------------------------------------------------------------- chapters
  bool isChapterDone(String id) => _data?.chapterDone.contains(id) ?? false;

  Future<void> toggleChapter(String id) async {
    if (_data == null) return;
    if (!_data!.chapterDone.remove(id)) _data!.chapterDone.add(id);
    await _commit();
  }

  bool isBookmarked(String id) => _data?.formulaBookmarks.contains(id) ?? false;

  Future<void> toggleBookmark(String id) async {
    if (_data == null) return;
    if (!_data!.formulaBookmarks.remove(id)) _data!.formulaBookmarks.add(id);
    await _commit();
  }

  // ---------------------------------------------------------------- sessions
  List<StudySession> sessionsOn(DateTime day) {
    final list = (_data?.sessions ?? [])
        .where((s) =>
            s.date.year == day.year && s.date.month == day.month && s.date.day == day.day)
        .toList()
      ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
    return list;
  }

  Future<void> upsertSession(StudySession s) async {
    if (_data == null) return;
    final i = _data!.sessions.indexWhere((e) => e.id == s.id);
    if (i >= 0) {
      _data!.sessions[i] = s;
    } else {
      _data!.sessions.add(s);
    }
    await _commit();
  }

  Future<void> deleteSession(String id) async {
    if (_data == null) return;
    _data!.sessions.removeWhere((e) => e.id == id);
    await _commit();
  }

  Future<void> toggleSession(String id) async {
    if (_data == null) return;
    final i = _data!.sessions.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final s = _data!.sessions[i];
    final nowDone = !s.isCompleted;
    _data!.sessions[i] = s.copyWith(
      isCompleted: nowDone,
      completedAt: nowDone ? DateTime.now() : s.completedAt,
      actualMinutes: nowDone ? s.durationMinutes : s.actualMinutes,
    );
    await _commit();
  }

  Future<void> completeSessionFromTimer(String id, int actualMinutes) async {
    if (_data == null) return;
    final i = _data!.sessions.indexWhere((e) => e.id == id);
    if (i < 0) return;
    _data!.sessions[i] = _data!.sessions[i].copyWith(
      isCompleted: true,
      completedAt: DateTime.now(),
      actualMinutes: actualMinutes,
    );
    await _commit();
  }

  // ----------------------------------------------------------------- routine
  List<RoutineBlock> routineOn(int weekday) {
    final list = (_data?.routine ?? [])
        .where((b) => b.dayOfWeek == weekday)
        .toList()
      ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
    return list;
  }

  Future<void> upsertRoutine(RoutineBlock b) async {
    if (_data == null) return;
    final i = _data!.routine.indexWhere((e) => e.id == b.id);
    if (i >= 0) {
      _data!.routine[i] = b;
    } else {
      _data!.routine.add(b);
    }
    await _commit();
  }

  Future<void> deleteRoutine(String id) async {
    if (_data == null) return;
    _data!.routine.removeWhere((e) => e.id == id);
    _data!.routineDone.removeWhere((k, _) => k.endsWith(':$id'));
    await _commit();
  }

  String _routineKey(DateTime day, String blockId) =>
      '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}:$blockId';

  bool isRoutineDoneOn(String blockId, DateTime day) =>
      _data?.routineDone[_routineKey(day, blockId)] ?? false;

  Future<void> toggleRoutineDone(String blockId, DateTime day) async {
    if (_data == null) return;
    final k = _routineKey(day, blockId);
    _data!.routineDone[k] = !(_data!.routineDone[k] ?? false);
    await _commit();
  }

  // ------------------------------------------------------------ backup/reset
  Future<String> exportBackup() async {
    if (_data == null) throw Exception('Nothing to export yet.');
    return _storage.exportBackupFile(_data!);
  }

  Future<UserData> parseImport(String path) => _storage.parseImportFile(path);

  Future<void> replaceData(UserData imported) async {
    _data = imported;
    await _commit();
  }

  Future<void> resetAll() async {
    await _storage.clear();
    _data = null;
    notifyListeners();
  }

  // ------------------------------------------------------------- statistics
  int minutesBySubject(String subjectId, {bool completedOnly = true}) {
    var total = 0;
    final myIds = subjects.map((s) => s.id).toSet();
    for (final s in _data?.sessions ?? <StudySession>[]) {
      if (s.subjectId != subjectId) continue;
      if (!myIds.contains(s.subjectId)) continue;
      if (completedOnly && !s.isCompleted) continue;
      total += s.actualMinutes ?? s.durationMinutes;
    }
    return total;
  }

  int get totalStudiedMinutes {
    final myIds = subjects.map((s) => s.id).toSet();
    var total = 0;
    for (final s in _data?.sessions ?? <StudySession>[]) {
      if (!s.isCompleted || !myIds.contains(s.subjectId)) continue;
      total += s.actualMinutes ?? s.durationMinutes;
    }
    return total;
  }

  int get completedSessions =>
      (_data?.sessions ?? []).where((s) => s.isCompleted).length;

  List<int> weekMinutes(DateTime anchor) {
    final monday = DateTime(anchor.year, anchor.month, anchor.day)
        .subtract(Duration(days: anchor.weekday - 1));
    final myIds = subjects.map((s) => s.id).toSet();
    return List.generate(7, (i) {
      final day = monday.add(Duration(days: i));
      var total = 0;
      for (final s in _data?.sessions ?? <StudySession>[]) {
        if (!s.isCompleted || !myIds.contains(s.subjectId)) continue;
        if (s.date.year == day.year && s.date.month == day.month && s.date.day == day.day) {
          total += s.actualMinutes ?? s.durationMinutes;
        }
      }
      return total;
    });
  }

  int get streakDays {
    final days = <DateTime>{};
    for (final s in _data?.sessions ?? <StudySession>[]) {
      if (s.isCompleted) {
        days.add(DateTime(s.date.year, s.date.month, s.date.day));
      }
    }
    for (final k in _data?.routineDone.keys ?? <String>[]) {
      if (!(_data!.routineDone[k] ?? false)) continue;
      final d = DateTime.tryParse(k.split(':').first);
      if (d != null) days.add(DateTime(d.year, d.month, d.day));
    }
    if (days.isEmpty) return 0;
    final today = DateTime.now();
    var cursor = DateTime(today.year, today.month, today.day);
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!days.contains(cursor)) return 0;
    }
    var count = 0;
    while (days.contains(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  SubjectDef? weakestSubject() {
    SubjectDef? weakest;
    double worst = 2;
    for (final s in subjects) {
      final chs = chaptersFor(s.id);
      if (chs.isEmpty) continue;
      final done = chs.where((c) => isChapterDone(c.id)).length;
      final pct = done / chs.length;
      if (pct < worst) {
        worst = pct;
        weakest = s;
      }
    }
    if (worst >= 1) return null;
    return weakest;
  }
}
