import 'student_profile.dart';
import 'study_session.dart';
import 'routine_block.dart';

/// The whole user library, persisted as ONE json file (v2).
/// Subject / chapter / formula *definitions* live in the curriculum
/// data file; only the student's progress is stored here.
class UserData {
  int version;
  StudentProfile? profile;
  Map<String, String> settings; // themeMode: dark|light|system, pomoMin: "25"
  Set<String> chapterDone;
  Set<String> formulaBookmarks;
  List<StudySession> sessions;
  List<RoutineBlock> routine;

  /// "yyyy-MM-dd:blockId" -> done (recurring routine checked off on a day)
  Map<String, bool> routineDone;

  UserData({
    this.version = 2,
    this.profile,
    Map<String, String>? settings,
    Set<String>? chapterDone,
    Set<String>? formulaBookmarks,
    List<StudySession>? sessions,
    List<RoutineBlock>? routine,
    Map<String, bool>? routineDone,
  })  : settings = settings ?? {'themeMode': 'dark', 'pomoMin': '25'},
        chapterDone = chapterDone ?? {},
        formulaBookmarks = formulaBookmarks ?? {},
        sessions = sessions ?? [],
        routine = routine ?? [],
        routineDone = routineDone ?? {};

  String get themeMode => settings['themeMode'] ?? 'dark';
  int get pomoMin => int.tryParse(settings['pomoMin'] ?? '25') ?? 25;

  Map<String, dynamic> toJson() => {
        'version': version,
        'exportedAt': DateTime.now().toIso8601String(),
        'profile': profile?.toJson(),
        'settings': settings,
        'chapterDone': chapterDone.toList(),
        'formulaBookmarks': formulaBookmarks.toList(),
        'sessions': sessions.map((e) => e.toJson()).toList(),
        'routine': routine.map((e) => e.toJson()).toList(),
        'routineDone': routineDone,
      };

  factory UserData.fromJson(Map<String, dynamic> j) {
    return UserData(
      version: 2,
      profile:
          j['profile'] != null ? StudentProfile.fromJson(j['profile']) : null,
      settings: (j['settings'] as Map?)?.map(
            (k, v) => MapEntry(k.toString(), v.toString()),
          ) ??
          {'themeMode': 'dark', 'pomoMin': '25'},
      chapterDone: ((j['chapterDone'] as List?) ?? []).map((e) => e.toString()).toSet(),
      formulaBookmarks:
          ((j['formulaBookmarks'] as List?) ?? []).map((e) => e.toString()).toSet(),
      sessions: ((j['sessions'] as List?) ?? [])
          .map((e) => StudySession.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      routine: ((j['routine'] as List?) ?? [])
          .map((e) => RoutineBlock.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      routineDone: ((j['routineDone'] as Map?) ?? {})
          .map((k, v) => MapEntry(k.toString(), v == true)),
    );
  }

  /// Convert an old v1 backup (profile/subjects/chapters/.../sessions/routine)
  /// into v2 user data so old backups still restore.
  factory UserData.fromLegacyV1(Map<String, dynamic> j) {
    final done = <String>{};
    final chapters = (j['chapters'] as List?) ?? [];
    for (final c in chapters) {
      final m = Map<String, dynamic>.from(c as Map);
      if (m['isCompleted'] == true && m['subjectId'] != null) {
        // old ids were like ch_12 — match by subject + number instead
        final num = m['number'];
        if (num != null) done.add('${m['subjectId']}_c$num');
      }
    }
    return UserData(
      version: 2,
      profile:
          j['profile'] != null ? StudentProfile.fromJson(j['profile']) : null,
      sessions: ((j['sessions'] as List?) ?? [])
          .map((e) => StudySession.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      routine: ((j['routine'] as List?) ?? [])
          .map((e) => RoutineBlock.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      chapterDone: done,
    );
  }
}
